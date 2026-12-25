import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/download.dart';
import '../../core/models/library_item.dart';
import '../../core/models/media.dart';

import '../../core/utils/source_name.dart';
import '../../data/library_repository.dart';
import '../../data/queue_repository.dart';
import '../../engine/engine_provider.dart';
import 'queue_eta.dart';

/// Downloads running at the same time.
const maxRunning = 2;

/// Order, limits, retries and persistence of the downloads.
class QueueNotifier extends Notifier<List<DownloadTask>> {
  final _subscriptions = <String, StreamSubscription<DownloadEvent>>{};
  late final _eta = QueueEta(_expire);

  QueueRepository get _repository => ref.read(queueRepositoryProvider);

  @override
  List<DownloadTask> build() {
    ref.onDispose(() {
      _eta.dispose();
      for (final subscription in _subscriptions.values) {
        subscription.cancel();
      }
    });
    // Whatever was active when the process died did not finish.
    final restored = [
      for (final task in _repository.initial)
        task.isActive
            ? task.copyWith(status: TaskStatus.paused, error: task.error)
            : task,
    ];
    for (final task in restored) {
      unawaited(_repository.save(task));
    }
    unawaited(
      ref.read(downloadEngineProvider).discardAllExcept({
        for (final task in restored)
          if (task.status != TaskStatus.done) task.id,
      }),
    );
    return restored;
  }

  void add(DownloadRequest request) {
    final task = DownloadTask(request: request);
    state = [...state, task];
    unawaited(_repository.save(task));
    _pump();
  }

  Future<void> pause(String id) async {
    if (!(_task(id)?.isActive ?? false)) return;
    // The status goes first, so that nothing restarts the task meanwhile.
    _update(id, (t) => t.copyWith(status: TaskStatus.paused));
    await _stop(id);
    _pump();
  }

  /// Also used to retry a failed task.
  void resume(String id) {
    final task = _task(id);
    if (task == null || task.isActive || task.status == TaskStatus.done) return;
    _update(id, (t) => t.copyWith(status: TaskStatus.queued, retried: false));
    _pump();
  }

  /// [reason] is stored with the tasks and shown with them.
  Future<void> pauseAll({String? reason}) =>
      pauseMany({for (final task in state) task.id}, reason: reason);

  Future<void> pauseMany(Set<String> ids, {String? reason}) async {
    final active = [
      for (final task in state)
        if (task.isActive && ids.contains(task.id)) task.id,
    ];
    // All statuses first, so that a freed slot starts none of them.
    for (final id in active) {
      _update(id, (t) => t.copyWith(status: TaskStatus.paused, error: reason));
    }
    for (final id in active) {
      await _stop(id);
    }
    _pump();
  }

  Future<void> remove(String id) async {
    final task = _task(id);
    if (task == null) return;
    state = state.where((t) => t.id != id).toList();
    unawaited(_repository.delete(id));
    await _stop(id);
    await ref.read(downloadEngineProvider).discard(id);
    _pump();
  }

  /// Starts queued tasks, oldest first, while there is a free slot.
  void _pump() {
    for (final task in state) {
      if (_subscriptions.length >= maxRunning) return;
      if (task.status != TaskStatus.queued) continue;
      if (_subscriptions.containsKey(task.id)) continue;
      _subscriptions[task.id] = ref
          .read(downloadEngineProvider)
          .download(task.request)
          .listen(_onEvent);
    }
  }

  /// Time left for a whole playlist; null while unknown or nothing of it runs.
  Duration? playlistEta(String playlistId) =>
      state.any(
        (t) =>
            t.request.playlistId == playlistId &&
            t.status == TaskStatus.running,
      )
      ? _eta.playlist(playlistId)
      : null;

  /// No progress for a while: the last estimate is no longer true.
  void _expire(String id) =>
      _update(id, (t) => t.copyWith(eta: () => null), save: false);

  void _progress(String id, double fraction) {
    final task = _task(id);
    if (task == null) return;
    final eta = _eta.add(task, fraction, state);
    _update(
      id,
      (t) => t.copyWith(progress: fraction, eta: () => eta),
      save: false,
    );
  }

  Future<void> _stop(String id) async {
    _eta.drop(id);
    final subscription = _subscriptions.remove(id);
    if (subscription == null) return;
    unawaited(subscription.cancel());
    await ref.read(downloadEngineProvider).cancel(id);
  }

  void _onEvent(DownloadEvent event) {
    final id = event.taskId;
    if (!_subscriptions.containsKey(id)) return;
    switch (event) {
      case StageChanged(:final stage):
        final status = stage == DownloadStage.processing
            ? TaskStatus.processing
            : TaskStatus.running;
        _update(id, (t) => t.copyWith(status: status));
      case ProgressChanged(:final fraction):
        // Too frequent to store; the next status change saves it.
        _progress(id, fraction);
      case MediaFound(:final resolution, :final format):
        // Audio is always converted, whatever the source was.
        final audio = _task(id)?.request.kind == MediaKind.audio;
        _update(
          id,
          (t) => t.copyWith(
            resolution: audio ? null : resolution,
            format: audio ? 'm4a' : format,
          ),
          save: false,
        );
      case DownloadFailed(:final message):
        _subscriptions.remove(id);
        _eta.drop(id);
        final retry = _isTransient(message) && !(_task(id)?.retried ?? true);
        _update(
          id,
          (t) => retry
              ? t.copyWith(status: TaskStatus.queued, retried: true)
              : t.copyWith(status: TaskStatus.failed, error: message),
        );
        _pump();
      case DownloadCompleted(:final path, :final sizeBytes, :final more):
        _subscriptions.remove(id);
        _eta.drop(id);
        // Into the library first: a done task always has its file there.
        // Last file first, so the newest-first library lists them in order.
        for (var i = more.length - 1; i >= 0; i--) {
          _publish(id, more[i].path, more[i].sizeBytes, number: i + 2);
        }
        _publish(id, path, sizeBytes);
        _update(
          id,
          (t) => t.copyWith(
            status: TaskStatus.done,
            progress: 1,
            path: path,
            format:
                t.request.fileExtension ??
                (isImagePath(path) ? extensionOf(path) : null),
          ),
        );
        _pump();
    }
  }

  /// Sites such as YouTube sometimes refuse a stream once.
  static bool _isTransient(String message) =>
      message.contains('HTTP Error 403');

  /// [number] counts the further files of one task.
  void _publish(String id, String path, int? sizeBytes, {int? number}) {
    final task = _task(id);
    if (task == null) return;
    final request = task.request;
    // A GIF can also come from yt-dlp, so the file decides. A direct download
    // was judged by its name, which its location may not show.
    final image = request.direct
        ? request.kind == MediaKind.image
        : isImagePath(path);
    unawaited(
      ref
          .read(libraryRepositoryProvider)
          .add(
            LibraryItem(
              id: number == null ? id : '$id.$number',
              title: number == null
                  ? request.title
                  : '${request.title} ($number)',
              kind: image ? MediaKind.image : request.kind,
              // The database keeps whole seconds and sorts by them.
              addedAt: DateTime.now().subtract(
                Duration(seconds: (number ?? 1) - 1),
              ),
              sizeBytes: sizeBytes,
              path: path,
              uploader: request.uploader,
              duration: request.duration,
              thumbnailUrl: request.thumbnailUrl,
              source: sourceName(request.page),
              resolution: image ? null : task.resolution,
              format: request.direct
                  ? request.fileExtension
                  : image
                  ? extensionOf(path)
                  : task.format,
              renamed: request.direct,
            ),
          ),
    );
  }

  DownloadTask? _task(String id) => state.where((t) => t.id == id).firstOrNull;

  void _update(
    String id,
    DownloadTask Function(DownloadTask) change, {
    bool save = true,
  }) {
    state = [for (final t in state) t.id == id ? change(t) : t];
    if (!save) return;
    if (_task(id) case final task?) unawaited(_repository.save(task));
  }
}

final queueProvider = NotifierProvider<QueueNotifier, List<DownloadTask>>(
  QueueNotifier.new,
);

final activeCountProvider = Provider<int>(
  (ref) => ref.watch(queueProvider).where((t) => t.isActive).length,
);

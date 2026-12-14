import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/download.dart';
import '../../core/models/library_item.dart';
import '../../core/utils/source_name.dart';
import '../../data/library_repository.dart';
import '../../engine/engine_provider.dart';

/// Minimal in-memory queue. Ordering, limits and persistence come in stage 3.
class QueueNotifier extends Notifier<List<DownloadTask>> {
  final _subscriptions = <String, StreamSubscription<DownloadEvent>>{};

  @override
  List<DownloadTask> build() {
    ref.onDispose(() {
      for (final subscription in _subscriptions.values) {
        subscription.cancel();
      }
    });
    return const [];
  }

  void add(DownloadRequest request) {
    state = [...state, DownloadTask(request: request)];
    _start(request);
  }

  Future<void> pause(String id) async {
    await _stop(id);
    _update(id, (task) => task.copyWith(status: TaskStatus.paused));
  }

  /// Also used to retry a failed task.
  void resume(String id) {
    final task = state.where((t) => t.id == id).firstOrNull;
    if (task == null || task.isActive) return;
    _update(id, (t) => t.copyWith(status: TaskStatus.queued));
    _start(task.request);
  }

  Future<void> remove(String id) async {
    await _stop(id);
    state = state.where((t) => t.id != id).toList();
  }

  void _start(DownloadRequest request) {
    final engine = ref.read(downloadEngineProvider);
    _subscriptions[request.id] = engine.download(request).listen(_onEvent);
  }

  Future<void> _stop(String id) async {
    final subscription = _subscriptions.remove(id);
    if (subscription == null) return;
    unawaited(subscription.cancel());
    await ref.read(downloadEngineProvider).cancel(id);
  }

  void _onEvent(DownloadEvent event) {
    final id = event.taskId;
    switch (event) {
      case StageChanged(:final stage):
        final status = stage == DownloadStage.processing
            ? TaskStatus.processing
            : TaskStatus.running;
        _update(id, (t) => t.copyWith(status: status));
      case ProgressChanged(:final fraction):
        _update(id, (t) => t.copyWith(progress: fraction));
      case DownloadFailed(:final message):
        _subscriptions.remove(id);
        _update(
          id,
          (t) => t.copyWith(status: TaskStatus.failed, error: message),
        );
      case DownloadCompleted(:final path, :final sizeBytes):
        _subscriptions.remove(id);
        _update(id, (t) => t.copyWith(status: TaskStatus.done, progress: 1));
        _publish(id, path, sizeBytes);
    }
  }

  void _publish(String id, String path, int? sizeBytes) {
    final request = state.where((t) => t.id == id).firstOrNull?.request;
    if (request == null) return;
    ref
        .read(libraryRepositoryProvider)
        .add(
          LibraryItem(
            id: id,
            title: request.title,
            kind: request.kind,
            addedAt: DateTime.now(),
            sizeBytes: sizeBytes,
            path: path,
            uploader: request.uploader,
            duration: request.duration,
            thumbnailUrl: request.thumbnailUrl,
            source: sourceName(request.url),
          ),
        );
  }

  void _update(String id, DownloadTask Function(DownloadTask) change) {
    state = [for (final t in state) t.id == id ? change(t) : t];
  }
}

final queueProvider = NotifierProvider<QueueNotifier, List<DownloadTask>>(
  QueueNotifier.new,
);

final activeCountProvider = Provider<int>(
  (ref) => ref.watch(queueProvider).where((t) => t.isActive).length,
);

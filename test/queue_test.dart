import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/data/queue_repository.dart';
import 'package:nagare/engine/background.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/engine/fake/fake_engine.dart';
import 'package:nagare/features/add_link/providers.dart';
import 'package:nagare/features/queue/notification_sync.dart';
import 'package:nagare/features/queue/providers.dart';
import 'package:nagare/l10n/app_localizations.dart';

/// Downloads move only when the test says so.
class _Engine extends FakeDownloadEngine {
  final running = <String, StreamController<DownloadEvent>>{};
  final started = <String>[];
  final discarded = <String>[];
  Set<String>? kept;

  @override
  Stream<DownloadEvent> download(DownloadRequest request) {
    started.add(request.id);
    final controller = StreamController<DownloadEvent>(sync: true);
    running[request.id] = controller;
    return controller.stream;
  }

  @override
  Future<void> cancel(String taskId) async => running.remove(taskId);

  @override
  Future<void> discard(String taskId) async => discarded.add(taskId);

  @override
  Future<void> discardAllExcept(Set<String> keep) async => kept = keep;

  void fail(String id, String message) =>
      running.remove(id)!.add(DownloadFailed(id, message));

  void finish(String id) => running
      .remove(id)!
      .add(DownloadCompleted(id, path: 'content://media/$id', sizeBytes: 7));
}

class _Notices implements Notifications {
  final shown = <TaskNotice>[];
  final dismissed = <String>[];
  final active = <bool>[];

  @override
  Future<void> show(TaskNotice notice) async => shown.add(notice);

  @override
  Future<void> dismiss(String taskId) async => dismissed.add(taskId);

  @override
  Future<void> setActive(
    bool value, {
    String text = '',
    String channel = '',
  }) async => active.add(value);
}

DownloadRequest _request(String id) =>
    DownloadRequest(id: id, url: 'https://youtu.be/$id', title: 'Title $id');

void main() {
  late _Engine engine;
  late MemoryLibraryRepository library;

  ProviderContainer create([List<DownloadTask> stored = const []]) {
    engine = _Engine();
    library = MemoryLibraryRepository();
    final container = ProviderContainer(
      overrides: [
        downloadEngineProvider.overrideWithValue(engine),
        libraryRepositoryProvider.overrideWithValue(library),
        queueRepositoryProvider.overrideWithValue(
          MemoryQueueRepository(stored),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Map<String, TaskStatus> statuses(ProviderContainer c) => {
    for (final t in c.read(queueProvider)) t.id: t.status,
  };

  Future<List<LibraryItem>> items() => library.watch().first;

  test('two run at once, the next starts when one ends', () async {
    final c = create();
    final queue = c.read(queueProvider.notifier);
    for (final id in ['a', 'b', 'c']) {
      queue.add(_request(id));
    }
    expect(engine.started, ['a', 'b']);
    engine.finish('a');
    expect(engine.started, ['a', 'b', 'c']);
    expect(statuses(c)['a'], TaskStatus.done);
    final item = (await items()).single;
    expect(item.path, 'content://media/a');
    expect(item.source, 'YouTube');
  });

  test('a 403 is retried once, other errors are not', () {
    final c = create();
    final queue = c.read(queueProvider.notifier);
    queue.add(_request('a'));
    queue.add(_request('b'));
    engine.fail('a', 'ERROR: HTTP Error 403: Forbidden');
    expect(engine.started, ['a', 'b', 'a']);
    expect(statuses(c)['a'], TaskStatus.queued);
    engine.fail('a', 'ERROR: HTTP Error 403: Forbidden');
    expect(statuses(c)['a'], TaskStatus.failed);
    engine.fail('b', 'ERROR: Unsupported URL');
    expect(statuses(c)['b'], TaskStatus.failed);
    expect(engine.started, hasLength(3));
    // A manual retry gets its own automatic one again.
    queue.resume('a');
    engine.fail('a', 'ERROR: HTTP Error 403: Forbidden');
    expect(statuses(c)['a'], TaskStatus.queued);
  });

  test('pause frees a slot, pause all leaves nothing running', () async {
    final c = create();
    final queue = c.read(queueProvider.notifier);
    for (final id in ['a', 'b', 'c']) {
      queue.add(_request(id));
    }
    await queue.pause('a');
    expect(engine.running.keys, ['b', 'c']);
    queue.resume('a');
    expect(statuses(c)['a'], TaskStatus.queued);
    await queue.pauseAll();
    expect(engine.running, isEmpty);
    expect(statuses(c).values.toSet(), {TaskStatus.paused});
    expect(engine.started, ['a', 'b', 'c']);
  });

  test('remove stops the task and deletes its files', () async {
    final c = create();
    final queue = c.read(queueProvider.notifier);
    queue.add(_request('a'));
    await queue.remove('a');
    expect(c.read(queueProvider), isEmpty);
    expect(engine.running, isEmpty);
    expect(engine.discarded, ['a']);
  });

  test('tasks that were active come back paused', () {
    final c = create([
      DownloadTask(request: _request('a'), status: TaskStatus.running),
      DownloadTask(request: _request('b'), status: TaskStatus.done),
      DownloadTask(request: _request('c')),
    ]);
    expect(statuses(c), {
      'a': TaskStatus.paused,
      'b': TaskStatus.done,
      'c': TaskStatus.paused,
    });
    expect(engine.started, isEmpty);
    expect(engine.kept, {'a', 'c'});
  });

  test('the time left is in the notification', () {
    final notices = _Notices();
    var time = DateTime(2026);
    final sync = NotificationSync(
      notices,
      () => lookupAppLocalizations(const Locale('en')),
      now: () => time,
    );
    final task = DownloadTask(
      request: _request('a'),
      status: TaskStatus.running,
      progress: 0.5,
    );
    sync.apply(const [], [task]);
    expect(notices.shown.last.text, 'Downloading · 50%');
    time = time.add(const Duration(seconds: 2));
    // The percentage is the same: the estimate alone is news too.
    final known = task.copyWith(eta: () => const Duration(minutes: 2));
    sync.apply([task], [known]);
    expect(notices.shown.last.text, 'Downloading · 50% · about 2 min left');
    expect(known.copyWith(status: TaskStatus.paused).eta, isNull);
  });

  test('notifications follow the queue', () async {
    final c = create([
      DownloadTask(request: _request('old'), status: TaskStatus.done),
    ]);
    final notices = _Notices();
    var time = DateTime(2026);
    final sync = NotificationSync(
      notices,
      () => lookupAppLocalizations(const Locale('en')),
      now: () => time,
    );
    c.listen(queueProvider, sync.apply, fireImmediately: true);
    expect(notices.shown, isEmpty);
    expect(notices.active, [false]);

    final queue = c.read(queueProvider.notifier);
    queue.add(_request('a'));
    expect(notices.active.last, true);
    expect(notices.shown.single.percent, isNull);

    void progress(double fraction) =>
        engine.running['a']!.add(ProgressChanged('a', fraction));
    engine.running['a']!.add(
      const StageChanged('a', DownloadStage.downloading),
    );
    await c.pump();
    notices.shown.clear();
    time = time.add(const Duration(seconds: 2));
    progress(0.1);
    await c.pump();
    progress(0.2);
    await c.pump();
    // The second update came too soon.
    expect(notices.shown.map((n) => n.percent), [10]);

    notices.shown.clear();
    engine.finish('a');
    await c.pump();
    await Future<void>.delayed(Duration.zero);
    final done = notices.shown.single;
    expect(done.kind, NoticeKind.done);
    expect(done.path, 'content://media/a');
    expect(notices.active.last, false);

    await queue.remove('a');
    await c.pump();
    expect(notices.dismissed.last, 'a');
  });

  test('a link is found in shared text', () {
    expect(
      extractLink('Look: https://vm.tiktok.com/abc/. Great!'),
      'https://vm.tiktok.com/abc/',
    );
    expect(extractLink('https://youtu.be/x?si=1'), 'https://youtu.be/x?si=1');
    expect(extractLink('no link here'), isNull);
  });
}

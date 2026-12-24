import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/data/database.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/data/queue_repository.dart';
import 'package:nagare/data/settings_store.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  DownloadTask task(String id) => DownloadTask(
    request: DownloadRequest(
      id: id,
      url: 'https://x/$id',
      title: id,
      kind: MediaKind.audio,
      maxHeight: 720,
      subtitles: const ['en', 'de'],
      duration: const Duration(seconds: 90),
    ),
  );

  test('the queue keeps its order and fields across updates', () async {
    final queue = await DriftQueueRepository.open(db);
    expect(queue.initial, isEmpty);
    await queue.save(task('b'));
    await queue.save(task('a'));
    await queue.save(
      task('b').copyWith(status: TaskStatus.failed, error: 'no'),
    );
    await queue.save(task('c'));
    await queue.delete('c');

    final restored = (await DriftQueueRepository.open(db)).initial;
    expect(restored.map((t) => t.id), ['b', 'a']);
    final first = restored.first;
    expect(first.status, TaskStatus.failed);
    expect(first.error, 'no');
    expect(first.request.kind, MediaKind.audio);
    expect(first.request.maxHeight, 720);
    expect(first.request.subtitles, ['en', 'de']);
    expect(first.request.duration, const Duration(seconds: 90));
  });

  test('the library is newest first and follows changes', () async {
    final library = DriftLibraryRepository(db);
    LibraryItem item(String id, int day) => LibraryItem(
      id: id,
      title: id,
      kind: MediaKind.video,
      addedAt: DateTime(2026, 12, day),
      path: 'content://$id',
    );
    final seen = expectLater(
      library.watch().map((items) => [for (final i in items) i.id]),
      emitsThrough(['new', 'old']),
    );
    await library.add(item('old', 1));
    await library.add(item('new', 2));
    await seen;
  });

  test('a library from schema 1 gets the new columns', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE library_entries (id TEXT NOT NULL PRIMARY KEY, '
            'title TEXT NOT NULL, kind TEXT NOT NULL, added_at INTEGER NOT '
            'NULL, uploader TEXT, duration_ms INTEGER, size_bytes INTEGER, '
            'path TEXT, thumbnail_url TEXT, source TEXT)',
          )
          ..execute(
            "INSERT INTO library_entries (id, title, kind, added_at) "
            "VALUES ('a', 'A', 'video', 0)",
          )
          ..execute(
            'CREATE TABLE tasks (id TEXT NOT NULL PRIMARY KEY, url TEXT NOT '
            'NULL, title TEXT NOT NULL, kind TEXT NOT NULL, max_height INTEGER, '
            'subtitles TEXT NOT NULL, uploader TEXT, duration_ms INTEGER, '
            'thumbnail_url TEXT, status TEXT NOT NULL, progress REAL NOT NULL, '
            'error TEXT, path TEXT)',
          )
          ..execute('PRAGMA user_version = 1'),
      ),
    );
    addTearDown(old.close);
    final library = DriftLibraryRepository(old);
    expect((await library.watch().first).single.resolution, isNull);
    await library.add(
      LibraryItem(
        id: 'a',
        title: 'A',
        kind: MediaKind.video,
        addedAt: DateTime(2026),
        resolution: 720,
        format: 'mkv',
      ),
    );
    final item = (await library.watch().first).single;
    expect((item.resolution, item.format), (720, 'mkv'));
  });

  test('settings survive a restart', () async {
    (await SettingsStore.open(db))
      ..write('themeMode', 'dark')
      ..write('height', '720')
      ..write('height', null);
    // Writes are not awaited by the store; a query runs after them.
    await db.select(db.settings).get();
    final settings = await SettingsStore.open(db);
    expect(settings.read('themeMode'), 'dark');
    expect(settings.read('height'), isNull);
  });
}

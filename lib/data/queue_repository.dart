import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/download.dart';
import '../core/utils/title.dart';
import 'database.dart';

abstract interface class QueueRepository {
  /// The tasks as stored at app start, oldest first.
  List<DownloadTask> get initial;

  /// Adds the task or replaces the one with the same id, keeping its place.
  Future<void> save(DownloadTask task);

  Future<void> delete(String id);
}

class MemoryQueueRepository implements QueueRepository {
  MemoryQueueRepository([this.initial = const []]);

  @override
  final List<DownloadTask> initial;

  @override
  Future<void> save(DownloadTask task) async {}

  @override
  Future<void> delete(String id) async {}
}

class DriftQueueRepository implements QueueRepository {
  DriftQueueRepository._(this._db, this.initial);

  static Future<DriftQueueRepository> open(AppDatabase db) async {
    final query = db.select(db.tasks)
      ..orderBy([
        (_) => OrderingTerm(expression: const CustomExpression<int>('rowid')),
      ]);
    final rows = await query.get();
    return DriftQueueRepository._(db, rows.map(_fromRow).toList());
  }

  final AppDatabase _db;

  @override
  final List<DownloadTask> initial;

  @override
  Future<void> save(DownloadTask task) =>
      _db.into(_db.tasks).insertOnConflictUpdate(_toRow(task));

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();

  static DownloadTask _fromRow(TaskRow row) => DownloadTask(
    request: DownloadRequest(
      id: row.id,
      url: row.url,
      // A direct download is titled by its file name, whatever that says.
      title: row.direct
          ? row.title
          : titleFor(row.url, title: row.title, uploader: row.uploader),
      referer: row.referer,
      fileName: row.fileName,
      direct: row.direct,
      kind: row.kind,
      maxHeight: row.maxHeight,
      subtitles: row.subtitles.isEmpty ? const [] : row.subtitles.split(','),
      uploader: row.uploader,
      duration: switch (row.durationMs) {
        final ms? => Duration(milliseconds: ms),
        null => null,
      },
      thumbnailUrl: row.thumbnailUrl,
      playlistId: row.playlistId,
      playlistTitle: row.playlistTitle,
    ),
    status: row.status,
    progress: row.progress,
    error: row.error,
    path: row.path,
  );

  static TaskRow _toRow(DownloadTask task) {
    final request = task.request;
    return TaskRow(
      id: request.id,
      url: request.url,
      title: request.title,
      kind: request.kind,
      maxHeight: request.maxHeight,
      subtitles: request.subtitles.join(','),
      uploader: request.uploader,
      durationMs: request.duration?.inMilliseconds,
      thumbnailUrl: request.thumbnailUrl,
      status: task.status,
      progress: task.progress,
      error: task.error,
      path: task.path,
      playlistId: request.playlistId,
      playlistTitle: request.playlistTitle,
      referer: request.referer,
      fileName: request.fileName,
      direct: request.direct,
    );
  }
}

final queueRepositoryProvider = Provider<QueueRepository>(
  (ref) => MemoryQueueRepository(),
);

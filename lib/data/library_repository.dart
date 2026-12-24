import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/library_item.dart';
import '../core/utils/title.dart';
import 'database.dart';

abstract interface class LibraryRepository {
  /// Emits the current list first, then every change. Newest first.
  Stream<List<LibraryItem>> watch();

  /// Adds the item or replaces the one with the same id.
  Future<void> add(LibraryItem item);

  Future<void> remove(String id);

  /// The current list, without listening.
  Future<List<LibraryItem>> all();
}

/// Used by tests and by the desktop build until it has a real engine.
class MemoryLibraryRepository implements LibraryRepository {
  MemoryLibraryRepository([List<LibraryItem> initial = const []])
    : _items = [...initial];

  final List<LibraryItem> _items;
  final _changes = StreamController<List<LibraryItem>>.broadcast();

  @override
  Stream<List<LibraryItem>> watch() => Stream.multi((listener) {
    listener.add(List.unmodifiable(_items));
    final subscription = _changes.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
  });

  @override
  Future<void> add(LibraryItem item) async {
    _items
      ..removeWhere((other) => other.id == item.id)
      ..insert(0, item);
    _changes.add(List.unmodifiable(_items));
  }

  @override
  Future<void> remove(String id) async {
    _items.removeWhere((item) => item.id == id);
    _changes.add(List.unmodifiable(_items));
  }

  @override
  Future<List<LibraryItem>> all() async => List.unmodifiable(_items);
}

class DriftLibraryRepository implements LibraryRepository {
  DriftLibraryRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<LibraryItem>> watch() {
    final query = _db.select(_db.libraryEntries)
      ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]);
    return query.watch().map((rows) => rows.map(_fromRow).toList());
  }

  @override
  Future<void> add(LibraryItem item) => _db
      .into(_db.libraryEntries)
      .insertOnConflictUpdate(
        LibraryRow(
          id: item.id,
          title: item.title,
          kind: item.kind,
          addedAt: item.addedAt,
          uploader: item.uploader,
          durationMs: item.duration?.inMilliseconds,
          sizeBytes: item.sizeBytes,
          path: item.path,
          thumbnailUrl: item.thumbnailUrl,
          source: item.source,
          resolution: item.resolution,
          format: item.format,
          renamed: item.renamed,
        ),
      );

  @override
  Future<void> remove(String id) =>
      (_db.delete(_db.libraryEntries)..where((t) => t.id.equals(id))).go();

  @override
  Future<List<LibraryItem>> all() async =>
      (await _db.select(_db.libraryEntries).get()).map(_fromRow).toList();

  static LibraryItem _fromRow(LibraryRow row) => LibraryItem(
    id: row.id,
    // Rows saved by earlier versions may hold a bare id.
    title: row.renamed
        ? row.title
        : readableTitle(row.title) ??
              fallbackTitle(uploader: row.uploader, source: row.source),
    renamed: row.renamed,
    kind: row.kind,
    addedAt: row.addedAt,
    uploader: row.uploader,
    duration: switch (row.durationMs) {
      final ms? => Duration(milliseconds: ms),
      null => null,
    },
    sizeBytes: row.sizeBytes,
    path: row.path,
    thumbnailUrl: row.thumbnailUrl,
    source: row.source,
    resolution: row.resolution,
    format: row.format,
  );
}

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => MemoryLibraryRepository(),
);

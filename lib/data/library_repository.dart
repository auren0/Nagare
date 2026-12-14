import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/library_item.dart';

abstract interface class LibraryRepository {
  /// Emits the current list first, then every change. Newest first.
  Stream<List<LibraryItem>> watch();

  LibraryItem? byId(String id);

  void add(LibraryItem item);
}

/// Temporary storage until the drift database (stage 3).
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
  LibraryItem? byId(String id) =>
      _items.where((item) => item.id == id).firstOrNull;

  @override
  void add(LibraryItem item) {
    _items.insert(0, item);
    _changes.add(List.unmodifiable(_items));
  }
}

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => MemoryLibraryRepository(),
);

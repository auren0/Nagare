import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/library_item.dart';
import '../../data/library_repository.dart';
import '../../data/settings_store.dart';
import '../../engine/platform_actions.dart';
import 'library_view.dart';

final libraryProvider = StreamProvider<List<LibraryItem>>(
  (ref) => ref.watch(libraryRepositoryProvider).watch(),
);

class LibrarySortNotifier extends Notifier<LibrarySort> {
  @override
  LibrarySort build() =>
      LibrarySort.values.asNameMap()[ref
          .watch(settingsStoreProvider)
          .read('librarySort')] ??
      LibrarySort.newest;

  void set(LibrarySort sort) {
    ref.read(settingsStoreProvider).write('librarySort', sort.name);
    state = sort;
  }
}

final librarySortProvider = NotifierProvider<LibrarySortNotifier, LibrarySort>(
  LibrarySortNotifier.new,
);

/// Ids of the items whose file is gone. Checked again whenever the library
/// changes; invalidate it to look at the disk once more.
final missingFilesProvider = FutureProvider.autoDispose<Set<String>>((
  ref,
) async {
  final items = await ref.watch(libraryProvider.future);
  final actions = ref.watch(platformActionsProvider);
  if (actions == null) return const {};
  final gone = await actions.missingFiles([
    for (final item in items) ?item.path,
  ]);
  return {
    for (final item in items)
      if (gone.contains(item.path)) item.id,
  };
});

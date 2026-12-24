import '../../core/models/library_item.dart';

enum LibrarySort { newest, oldest, name, largest }

/// The items that match [query] in the title, uploader or site, in order.
List<LibraryItem> arrangeLibrary(
  List<LibraryItem> items, {
  String query = '',
  LibrarySort sort = LibrarySort.newest,
}) {
  final needle = query.trim().toLowerCase();
  final found = [
    for (final item in items)
      if (needle.isEmpty ||
          [
            item.title,
            item.uploader,
            item.source,
          ].any((text) => text?.toLowerCase().contains(needle) ?? false))
        item,
  ];
  return found..sort(
    (a, b) => switch (sort) {
      LibrarySort.newest => b.addedAt.compareTo(a.addedAt),
      LibrarySort.oldest => a.addedAt.compareTo(b.addedAt),
      LibrarySort.name => a.title.toLowerCase().compareTo(
        b.title.toLowerCase(),
      ),
      LibrarySort.largest => (b.sizeBytes ?? 0).compareTo(a.sizeBytes ?? 0),
    },
  );
}

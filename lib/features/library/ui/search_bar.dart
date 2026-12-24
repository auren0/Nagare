import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/menu_item.dart';
import '../../../l10n/app_localizations.dart';
import '../library_view.dart';
import '../providers.dart';

/// The search field of Downloads with the sort menu next to it.
class LibrarySearchBar extends ConsumerWidget {
  const LibrarySearchBar({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final sort = ref.watch(librarySortProvider);
    String label(LibrarySort sort) => switch (sort) {
      LibrarySort.newest => l10n.sortNewest,
      LibrarySort.oldest => l10n.sortOldest,
      LibrarySort.name => l10n.sortName,
      LibrarySort.largest => l10n.sortSize,
    };
    IconData icon(LibrarySort sort) => switch (sort) {
      LibrarySort.newest => FluentIcons.clock_20_regular,
      LibrarySort.oldest => FluentIcons.history_20_regular,
      LibrarySort.name => FluentIcons.text_sort_ascending_20_regular,
      LibrarySort.largest => FluentIcons.data_bar_vertical_20_regular,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) => TextField(
                controller: controller,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: colors.surfaceContainer,
                  hintText: l10n.search,
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  prefixIcon: const Icon(FluentIcons.search_20_regular),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clearSearch,
                          icon: const Icon(FluentIcons.dismiss_20_regular),
                          onPressed: controller.clear,
                        ),
                ),
              ),
            ),
          ),
          PopupMenuButton<LibrarySort>(
            tooltip: l10n.sort,
            icon: const Icon(FluentIcons.arrow_sort_24_regular),
            onSelected: ref.read(librarySortProvider.notifier).set,
            itemBuilder: (_) => [
              for (final value in LibrarySort.values)
                iconMenuItem(
                  // The chosen order gets the check mark.
                  value == sort ? FluentIcons.checkmark_20_filled : icon(value),
                  label(value),
                  value: value,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

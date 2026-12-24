import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/widgets/collapsible.dart';
import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/optional_scrollbar.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../core/models/library_item.dart';
import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';
import '../library_view.dart';
import '../providers.dart';
import 'active_downloads.dart';
import 'delete_dialog.dart';
import 'filter_bar.dart';
import 'missing_banner.dart';
import 'search_bar.dart';
import 'video_row.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  MediaKind? _kind;
  String? _source;
  final _selected = <String>{};
  var _count = 0;
  final _search = TextEditingController();
  late final _lifecycle = AppLifecycleListener(
    // Files may have been deleted by another app meanwhile.
    onResume: () => ref.invalidate(missingFilesProvider),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _search.dispose();
    super.dispose();
  }

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(libraryProvider).value ?? const [];
    final sources = {for (final item in items) ?item.source}.toList();
    // A site whose last file is gone has no chip to switch its filter off.
    final source = sources.contains(_source) ? _source : null;
    final images = items.any((item) => item.kind == MediaKind.image);
    final kind = _kind == MediaKind.image && !images ? null : _kind;
    final shown = arrangeLibrary(
      [
        for (final LibraryItem item in items)
          if ((kind == null || item.kind == kind) &&
              (source == null || item.source == source))
            item,
      ],
      query: _search.text,
      sort: ref.watch(librarySortProvider),
    );
    final missing = ref.watch(missingFilesProvider).value ?? const {};
    // Only what the filters show can be selected.
    _selected.retainAll({for (final item in shown) item.id});
    final selecting = _selected.isNotEmpty;
    // The count stays while its title fades out.
    if (selecting) _count = _selected.length;
    final duration = motion(context);
    Widget fade(
      Widget child, {
      AlignmentGeometry alignment = Alignment.center,
    }) => AnimatedSwitcher(
      duration: duration,
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      child: child,
    );
    final page = OptionalScrollbar(
      builder: (scroll) => LargeTitlePage(
        controller: scroll,
        title: selecting ? l10n.selected(_count) : l10n.downloads,
        titleWidget: fade(
          Text(
            selecting ? l10n.selected(_count) : l10n.downloads,
            key: ValueKey(selecting),
          ),
          alignment: AlignmentDirectional.centerStart,
        ),
        leading: fade(
          selecting
              ? IconButton(
                  key: const ValueKey('close'),
                  tooltip: l10n.cancel,
                  icon: const Icon(FluentIcons.dismiss_24_regular),
                  onPressed: () => setState(_selected.clear),
                )
              : const BackButton(key: ValueKey('back')),
        ),
        actions: [
          // The selection's buttons slide in from the side.
          AnimatedSwitcher(
            duration: duration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: !selecting
                ? const SizedBox.shrink()
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.selectAll,
                        icon: const Icon(FluentIcons.select_all_on_24_regular),
                        onPressed: () => setState(
                          () => _selected.addAll([
                            for (final item in shown) item.id,
                          ]),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(FluentIcons.delete_24_regular),
                        onPressed: () =>
                            confirmDelete(context, ref, {..._selected}),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
          ),
        ],
        slivers: [
          if (items.isNotEmpty)
            SliverToBoxAdapter(child: LibrarySearchBar(controller: _search)),
          if (items.isNotEmpty)
            SliverToBoxAdapter(
              child: FilterBar(
                kind: kind,
                source: source,
                sources: sources,
                images: images,
                onKind: (kind) => setState(() => _kind = kind),
                onSource: (source) => setState(() => _source = source),
              ),
            ),
          // These two always have their sliver: the list below keeps its
          // place, and the rows their animations.
          SliverToBoxAdapter(
            child: Collapsible(
              open: !selecting && _search.text.isEmpty,
              child: const ActiveDownloads(),
            ),
          ),
          SliverToBoxAdapter(
            child: Collapsible(
              open: !selecting && missing.isNotEmpty,
              child: missing.isEmpty
                  ? const SizedBox.shrink()
                  : MissingBanner(ids: missing),
            ),
          ),
          if (shown.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: EmptyState(
                  icon: items.isEmpty
                      ? FluentIcons.video_clip_multiple_24_regular
                      : FluentIcons.filter_24_regular,
                  text: items.isEmpty ? l10n.libraryEmpty : l10n.filterEmpty,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.builder(
                itemCount: shown.length,
                itemBuilder: (context, i) => GroupItem(
                  first: i == 0,
                  last: i == shown.length - 1,
                  child: VideoRow(
                    item: shown[i],
                    selected: selecting
                        ? _selected.contains(shown[i].id)
                        : null,
                    onSelect: () => _toggle(shown[i].id),
                    missing: missing.contains(shown[i].id),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_selected.clear);
      },
      child: page,
    );
  }
}

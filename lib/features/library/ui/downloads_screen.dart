import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/widgets/collapsible.dart';
import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/item_transitions.dart';
import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/optional_scrollbar.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../app/widgets/toast.dart';
import '../../../core/models/library_item.dart';
import '../../../core/models/media.dart';
import '../../../data/library_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../library_view.dart';
import '../providers.dart';
import '../remover.dart';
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

  /// What the banner last showed, so that it keeps its text while closing.
  var _bannerIds = const <String>{};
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

  /// Removes the entries and offers to bring them back.
  Future<void> _cleanUp(Set<String> ids) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(libraryRepositoryProvider);
    final remover = ref.read(downloadRemoverProvider);
    final removed = [
      for (final item in await repository.all())
        if (ids.contains(item.id)) item,
    ];
    // Only the entries: there is nothing left to delete.
    await remover.remove(ids, files: false);
    if (!messenger.mounted) return;
    showToast(
      messenger,
      l10n.removedMissing(removed.length),
      icon: FluentIcons.broom_24_regular,
      action: ToastAction(
        label: l10n.undo,
        icon: FluentIcons.arrow_undo_20_regular,
        onPressed: () async {
          for (final item in removed) {
            await repository.add(item);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final library = ref.watch(libraryProvider);
    final items = library.value ?? const <LibraryItem>[];
    final sources = {for (final item in items) ?item.source}.toList();
    // A site whose last file is gone has no chip to switch its filter off.
    final source = sources.contains(_source) ? _source : null;
    final images = items.any((item) => item.kind == MediaKind.image);
    final files = items.any((item) => item.kind == MediaKind.file);
    final empty =
        _kind == MediaKind.image && !images ||
        _kind == MediaKind.file && !files;
    final kind = empty ? null : _kind;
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
    final ids = {for (final item in items) item.id};
    // The check lags behind the library: skip what is no longer listed.
    final gone = missing.intersection(ids);
    if (gone.isNotEmpty) _bannerIds = gone;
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
          SliverToBoxAdapter(
            child: Collapsible(
              open: items.isNotEmpty,
              child: LibrarySearchBar(controller: _search),
            ),
          ),
          SliverToBoxAdapter(
            child: Collapsible(
              open: items.isNotEmpty,
              child: FilterBar(
                kind: kind,
                source: source,
                sources: sources,
                images: images,
                files: files,
                onKind: (kind) => setState(() => _kind = kind),
                onSource: (source) => setState(() => _source = source),
              ),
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
              open: !selecting && gone.isNotEmpty,
              child: _bannerIds.isEmpty
                  ? const SizedBox.shrink()
                  : MissingBanner(
                      count: _bannerIds.length,
                      onCleanUp: () => _cleanUp(gone),
                    ),
            ),
          ),
          // Not before the library is read: its files would all unfold.
          if (library.hasValue)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: AnimatedItems(
                lazy: true,
                items: shown,
                id: (item) => item.id,
                builder: (context, entries, list) {
                  final index = {
                    for (final (i, entry) in entries.indexed) entry.id: i,
                  };
                  return SliverList.builder(
                    itemCount: entries.length,
                    findChildIndexCallback: (key) =>
                        index[(key as ValueKey<String>).value],
                    itemBuilder: (context, i) {
                      final ItemEntry(:id, :item) = entries[i];
                      return list.row(
                        entries[i],
                        GroupItem(
                          first: id == shown.firstOrNull?.id,
                          last: id == shown.lastOrNull?.id,
                          child: VideoRow(
                            item: item,
                            selected: selecting ? _selected.contains(id) : null,
                            onSelect: () => _toggle(id),
                            missing: missing.contains(id),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          if (shown.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: duration,
                  builder: (context, value, child) =>
                      Opacity(opacity: value, child: child),
                  child: EmptyState(
                    icon: items.isEmpty
                        ? FluentIcons.video_clip_multiple_24_regular
                        : FluentIcons.filter_24_regular,
                    text: items.isEmpty ? l10n.libraryEmpty : l10n.filterEmpty,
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../core/models/library_item.dart';
import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'filter_bar.dart';
import 'video_row.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  MediaKind? _kind;
  String? _source;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(libraryProvider).value ?? const [];
    final sources = {for (final item in items) ?item.source}.toList();
    // A site whose last file is gone has no chip to switch its filter off.
    final source = sources.contains(_source) ? _source : null;
    final images = items.any((item) => item.kind == MediaKind.image);
    final kind = _kind == MediaKind.image && !images ? null : _kind;
    final shown = [
      for (final LibraryItem item in items)
        if ((kind == null || item.kind == kind) &&
            (source == null || item.source == source))
          item,
    ];
    return LargeTitlePage(
      title: l10n.downloads,
      slivers: [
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
        if (shown.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(items.isEmpty ? l10n.libraryEmpty : l10n.filterEmpty),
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
                child: VideoRow(item: shown[i]),
              ),
            ),
          ),
      ],
    );
  }
}

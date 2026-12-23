import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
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

  bool _matches(LibraryItem item) =>
      (_kind == null || item.kind == _kind) &&
      (_source == null || item.source == _source);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(libraryProvider).value ?? const [];
    final shown = items.where(_matches).toList();
    return LargeTitlePage(
      title: l10n.downloads,
      slivers: [
        if (items.isNotEmpty)
          SliverToBoxAdapter(
            child: FilterBar(
              kind: _kind,
              source: _source,
              sources: {for (final item in items) ?item.source}.toList(),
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
          SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: maxContentWidth,
              mainAxisExtent: VideoRow.height,
            ),
            itemCount: shown.length,
            itemBuilder: (context, i) => VideoRow(item: shown[i]),
          ),
      ],
    );
  }
}

import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/file_icon.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../core/models/media.dart';
import '../../../core/utils/file_name.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../enqueue.dart';
import 'sheet_actions.dart';

/// What a scan of the page found, to choose what to download.
class FoundStep extends ConsumerStatefulWidget {
  const FoundStep({
    super.key,
    required this.page,
    required this.kind,
    this.height,
  });

  final PageMedia page;
  final MediaKind kind;
  final int? height;

  @override
  ConsumerState<FoundStep> createState() => _FoundStepState();
}

class _FoundStepState extends ConsumerState<FoundStep> {
  /// Indices into the items; the first one, the likeliest, at first.
  final _chosen = {0};

  void _download() {
    final page = widget.page;
    enqueue(
      ref,
      PageMedia(
        url: page.url,
        title: page.title,
        thumbnailUrl: page.thumbnailUrl,
        items: [
          for (final (i, item) in page.items.indexed)
            if (_chosen.contains(i)) item,
        ],
      ),
      kind: widget.kind,
      maxHeight: widget.height,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = widget.page.items;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.page.title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.foundOnPage(items.length)),
        const SizedBox(height: 12),
        SizedBox(
          // Long lists scroll inside, so the buttons stay in sight.
          height: min(
            items.length * 74,
            MediaQuery.sizeOf(context).height * 0.45,
          ).toDouble(),
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              final suffix = extensionSuffix(Uri.parse(item.url).path);
              final type = suffix.isEmpty ? null : suffix.substring(1);
              return GroupItem(
                first: i == 0,
                last: i == items.length - 1,
                child: CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _chosen.contains(i),
                  onChanged: (on) =>
                      setState(() => on! ? _chosen.add(i) : _chosen.remove(i)),
                  title: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    joinFacts([
                      item.isStream ? l10n.stream : null,
                      type?.toUpperCase(),
                      item.size == null ? null : formatSize(l10n, item.size!),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  secondary: Icon(
                    item.isStream
                        ? FluentIcons.live_24_regular
                        : fileIcon(type),
                  ),
                ),
              );
            },
          ),
        ),
        SheetActions(
          confirmLabel: l10n.downloadCount(_chosen.length),
          onConfirm: _chosen.isEmpty ? null : _download,
        ),
      ],
    );
  }
}

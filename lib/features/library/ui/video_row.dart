import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/menu_item.dart';
import '../../../app/widgets/source_logo.dart';
import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/library_item.dart';
import '../../../core/utils/format.dart';
import '../../player/open_media.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';
import 'delete_dialog.dart';

/// A downloaded file: preview, title with details and its size on the right.
class VideoRow extends ConsumerWidget {
  const VideoRow({
    super.key,
    required this.item,
    required this.onSelect,
    this.selected,
  });

  final LibraryItem item;

  /// Null outside of the selection mode.
  final bool? selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final actions = ref.watch(platformActionsProvider);
    final by = joinFacts([item.source, item.uploader]);
    final facts = joinFacts([
      if (item.duration case final duration?) formatDuration(duration),
      formatQuality(item.resolution, item.format),
    ]);
    final details = [by, facts].where((line) => line.isNotEmpty).join('\n');
    final canOpen = actions != null && item.path != null;
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
      selected: selected ?? false,
      horizontalTitleGap: 12,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 80,
          height: 52,
          child: Thumbnail(
            url: item.thumbnailUrl,
            kind: item.kind,
            path: item.path,
          ),
        ),
      ),
      title: Text(
        item.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: details.isEmpty
          ? null
          : SourceText(
              item.source,
              details,
              maxLines: 2,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.sizeBytes case final size?)
            Text(formatSize(l10n, size), style: theme.textTheme.labelLarge),
          const SizedBox(width: 8),
          if (selected case final selected?)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                selected
                    ? FluentIcons.checkbox_checked_24_filled
                    : FluentIcons.checkbox_unchecked_24_regular,
              ),
            )
          else
            PopupMenuButton<void>(
              tooltip: l10n.more,
              icon: const Icon(FluentIcons.more_vertical_20_regular),
              itemBuilder: (_) => [
                if (canOpen)
                  iconMenuItem(
                    FluentIcons.open_20_regular,
                    l10n.openFile,
                    onTap: () => openExternally(context, actions, item.path!),
                  ),
                iconMenuItem(
                  FluentIcons.select_all_on_20_regular,
                  l10n.select,
                  onTap: onSelect,
                ),
                iconMenuItem(
                  FluentIcons.delete_20_regular,
                  l10n.delete,
                  onTap: () =>
                      confirmDelete(context, ref, {item.id}, title: item.title),
                ),
              ],
            ),
        ],
      ),
      onLongPress: onSelect,
      onTap: selected != null
          ? onSelect
          : () => openMedia(
              context,
              ref,
              id: item.id,
              kind: item.kind,
              path: item.path,
            ),
    );
  }
}

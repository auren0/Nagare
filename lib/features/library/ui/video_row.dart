import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/library_item.dart';
import '../../../core/utils/format.dart';
import '../../../engine/download_engine.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';

/// A downloaded file: preview, title with details and its size on the right.
class VideoRow extends ConsumerWidget {
  const VideoRow({super.key, required this.item});

  final LibraryItem item;

  Future<void> _openFile(
    BuildContext context,
    PlatformActions actions,
    String path,
  ) async {
    try {
      await actions.openFile(path);
    } on EngineException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final actions = ref.watch(platformActionsProvider);
    final by = joinFacts([item.uploader, item.source]);
    final facts = joinFacts([
      if (item.duration case final duration?) formatDuration(duration),
      formatQuality(item.resolution, item.format),
    ]);
    final details = [by, facts].where((line) => line.isNotEmpty).join('\n');
    final canOpen = actions != null && item.path != null;
    return ListTile(
      contentPadding: EdgeInsets.fromLTRB(12, 4, canOpen ? 4 : 16, 4),
      horizontalTitleGap: 12,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 80,
          height: 52,
          child: Thumbnail(url: item.thumbnailUrl, kind: item.kind),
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
          : Text(
              details,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.sizeBytes case final size?)
            Text(formatSize(l10n, size), style: theme.textTheme.labelLarge),
          if (canOpen)
            PopupMenuButton<void>(
              tooltip: l10n.more,
              icon: const Icon(FluentIcons.more_vertical_20_regular),
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: () => _openFile(context, actions, item.path!),
                  child: Row(
                    children: [
                      const Icon(FluentIcons.open_20_regular),
                      const SizedBox(width: 12),
                      Text(l10n.openFile),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      onTap: () => context.push('/player/${item.id}'),
    );
  }
}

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

class VideoRow extends ConsumerWidget {
  const VideoRow({super.key, required this.item});

  static const height = 122.0;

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
    final muted = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: () => context.push('/player/${item.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Thumbnail(url: item.thumbnailUrl, kind: item.kind),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  if (item.uploader case final uploader?)
                    Text(
                      uploader,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  if (item.sizeBytes case final size?)
                    Text(
                      formatSize(l10n, size),
                      style: theme.textTheme.labelSmall?.copyWith(color: muted),
                    ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: actions != null && item.path != null
                  ? PopupMenuButton<void>(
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
                    )
                  : const SizedBox(width: 12),
            ),
          ],
        ),
      ),
    );
  }
}

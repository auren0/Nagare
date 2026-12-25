import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/error_details.dart';
import '../../../app/widgets/fixed_lines.dart';
import '../../../app/widgets/media_text.dart';
import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/download.dart';
import '../../../l10n/app_localizations.dart';
import '../../player/open_media.dart';
import '../providers.dart';
import 'task_menu.dart';
import 'task_status.dart';

/// One download of a playlist: its state and what can be done with it.
class PlaylistRow extends ConsumerWidget {
  const PlaylistRow({super.key, required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final queue = ref.read(queueProvider.notifier);
    final request = task.request;
    final done = task.status == TaskStatus.done;
    Widget action(String tooltip, IconData icon, VoidCallback onPressed) =>
        IconButton(tooltip: tooltip, icon: Icon(icon), onPressed: onPressed);
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
      horizontalTitleGap: 12,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 64,
          height: 36,
          child: Thumbnail(
            url: request.thumbnailUrl,
            kind: request.kind,
            path: task.path,
            format: request.fileExtension,
          ),
        ),
      ),
      title: Text(
        request.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: lineGap),
          // Room for the time left, so that the row does not grow with it.
          FixedLines(
            lines: task.status == TaskStatus.running ? 2 : 1,
            style: theme.textTheme.labelMedium,
            child: Text(
              taskStatusLines(l10n, task),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium,
            ),
          ),
          if (task.error case final error?) ErrorDetails(error),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (task.isActive)
            action(
              l10n.pause,
              FluentIcons.pause_24_regular,
              () => queue.pause(task.id),
            ),
          if (task.status == TaskStatus.paused)
            action(
              l10n.resume,
              FluentIcons.play_24_regular,
              () => queue.resume(task.id),
            ),
          if (task.status == TaskStatus.failed)
            action(
              l10n.retry,
              FluentIcons.arrow_clockwise_24_regular,
              () => queue.resume(task.id),
            ),
          TaskMenu(task: task),
        ],
      ),
      onTap: done
          ? () => openMedia(
              context,
              ref,
              id: task.id,
              kind: request.kind,
              path: task.path,
              format: request.fileExtension,
            )
          : null,
    );
  }
}

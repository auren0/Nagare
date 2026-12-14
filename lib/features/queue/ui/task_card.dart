import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/download.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

class TaskCard extends ConsumerWidget {
  const TaskCard({super.key, required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final queue = ref.read(queueProvider.notifier);
    final request = task.request;
    final status = switch (task.status) {
      TaskStatus.queued => l10n.statusQueued,
      // Reading the link takes seconds before the first byte arrives.
      TaskStatus.running when task.progress == 0 => l10n.preparing,
      TaskStatus.running => l10n.statusRunning,
      TaskStatus.processing => l10n.statusProcessing,
      TaskStatus.paused => l10n.statusPaused,
      TaskStatus.done => l10n.statusDone,
      TaskStatus.failed => l10n.statusFailed,
    };
    Widget action(String tooltip, IconData icon, VoidCallback onPressed) =>
        IconButton(tooltip: tooltip, icon: Icon(icon), onPressed: onPressed);
    return Card.filled(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Thumbnail(url: request.thumbnailUrl, kind: request.kind),
          ),
          LinearProgressIndicator(value: task.progress),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                if (request.uploader case final uploader?)
                  Text(uploader, style: theme.textTheme.bodySmall),
                if (task.error case final error?)
                  Text(
                    error,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$status · ${(task.progress * 100).round()}%',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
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
                    action(
                      l10n.remove,
                      FluentIcons.dismiss_24_regular,
                      () => queue.remove(task.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

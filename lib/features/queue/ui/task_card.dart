import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/source_logo.dart';
import '../../../core/models/download.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/source_name.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/providers.dart';
import '../providers.dart';
import 'task_preview.dart';

class TaskCard extends ConsumerWidget {
  const TaskCard({super.key, required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final queue = ref.read(queueProvider.notifier);
    final request = task.request;
    final done = task.status == TaskStatus.done;
    // After a restart only the library knows the details of a finished file.
    final file = done
        ? ref
              .watch(libraryProvider)
              .value
              ?.where((item) => item.id == task.id)
              .firstOrNull
        : null;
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
    final source = sourceName(request.url);
    final facts = joinFacts([
      source,
      formatQuality(
        task.resolution ?? file?.resolution,
        task.format ?? file?.format,
      ),
      if (file?.sizeBytes case final size?) formatSize(l10n, size),
    ]);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget action(String tooltip, IconData icon, VoidCallback onPressed) =>
        IconButton(tooltip: tooltip, icon: Icon(icon), onPressed: onPressed);
    return Card.filled(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TaskPreview(task: task),
          if (!done) LinearProgressIndicator(value: task.progress),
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
                  Text(uploader, style: muted),
                if (facts.isNotEmpty) SourceText(source, facts, style: muted),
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
                        done
                            ? status
                            : '$status · ${(task.progress * 100).round()}%',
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

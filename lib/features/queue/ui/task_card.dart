import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/fixed_lines.dart';
import '../../../app/widgets/source_logo.dart';
import '../../../core/models/download.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/source_name.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/providers.dart';
import '../providers.dart';
import 'task_menu.dart';
import 'task_preview.dart';
import 'task_status.dart';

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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Every line keeps its place, so that all cards are equal.
                FixedLines(
                  lines: 2,
                  style: theme.textTheme.titleSmall,
                  child: Text(
                    file != null && file.renamed ? file.title : request.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                FixedLines(
                  style: muted,
                  child: Text(
                    request.uploader ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                FixedLines(
                  style: muted,
                  child: SourceText(source, facts, style: muted, maxLines: 1),
                ),
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          taskStatusLines(l10n, task),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                      TaskMenu(task: task),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/download.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final queue = ref.read(queueProvider.notifier);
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
    return ListTile(
      title: Text(
        task.request.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$status · ${(task.progress * 100).round()}%'),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: task.progress),
          if (task.error case final error?)
            Text(
              error,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (task.isActive)
            IconButton(
              tooltip: l10n.pause,
              icon: const Icon(FluentIcons.pause_24_regular),
              onPressed: () => queue.pause(task.id),
            ),
          if (task.status == TaskStatus.paused)
            IconButton(
              tooltip: l10n.resume,
              icon: const Icon(FluentIcons.play_24_regular),
              onPressed: () => queue.resume(task.id),
            ),
          if (task.status == TaskStatus.failed)
            IconButton(
              tooltip: l10n.retry,
              icon: const Icon(FluentIcons.arrow_clockwise_24_regular),
              onPressed: () => queue.resume(task.id),
            ),
          IconButton(
            tooltip: l10n.remove,
            icon: const Icon(FluentIcons.dismiss_24_regular),
            onPressed: () => queue.remove(task.id),
          ),
        ],
      ),
    );
  }
}

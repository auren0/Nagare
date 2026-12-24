import '../../../core/models/download.dart';
import '../../../l10n/app_localizations.dart';

/// The state of a download in words, with the percentage while unfinished.
String taskStatusText(AppLocalizations l10n, DownloadTask task) {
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
  return task.status == TaskStatus.done || task.status == TaskStatus.failed
      ? status
      : '$status · ${(task.progress * 100).round()}%';
}

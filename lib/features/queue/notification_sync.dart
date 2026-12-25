import 'dart:async';

import '../../app/widgets/error_details.dart';
import '../../core/models/download.dart';
import '../../core/utils/file_name.dart';
import '../../core/utils/format.dart';
import '../../engine/background.dart';
import '../../l10n/app_localizations.dart';

/// Turns queue changes into system notifications.
class NotificationSync {
  NotificationSync(this._notifications, this._l10n, {this.now = DateTime.now});

  final Notifications _notifications;
  final AppLocalizations Function() _l10n;
  final DateTime Function() now;

  /// Android drops updates that come too fast.
  static const _interval = Duration(seconds: 1);

  final _shown = <String, DateTime>{};
  String? _summary;

  void apply(List<DownloadTask>? previous, List<DownloadTask> tasks) {
    final l10n = _l10n();
    final before = {for (final t in previous ?? const []) t.id: t};
    final active = tasks.where((t) => t.isActive).length;
    final summary = active == 0 ? '' : l10n.notificationActive(active);
    if (summary != _summary) {
      _summary = summary;
      unawaited(
        _notifications.setActive(
          active > 0,
          text: summary,
          channel: l10n.channelProgress,
        ),
      );
    }
    for (final task in tasks) {
      _task(before.remove(task.id), task, l10n);
    }
    for (final id in before.keys) {
      _shown.remove(id);
      unawaited(_notifications.dismiss(id));
    }
  }

  void _task(DownloadTask? old, DownloadTask task, AppLocalizations l10n) {
    final changed = old?.status != task.status;
    if (task.isActive) {
      final percent = (task.progress * 100).floor();
      if (!changed) {
        if (percent == (old!.progress * 100).floor() && task.eta == old.eta) {
          return;
        }
        final last = _shown[task.id];
        if (last != null && now().difference(last) < _interval) return;
      }
      // A paused or failed notice would otherwise stay next to the new one.
      if (old != null && !old.isActive) {
        unawaited(_notifications.dismiss(task.id));
      }
      _shown[task.id] = now();
      _progress(task, percent, l10n);
      return;
    }
    // Restored tasks are not news.
    if (!changed || old == null) return;
    _shown.remove(task.id);
    _finished(task, l10n);
  }

  void _progress(DownloadTask task, int percent, AppLocalizations l10n) {
    final processing = task.status == TaskStatus.processing;
    final waiting = task.status == TaskStatus.queued || percent == 0;
    unawaited(
      _notifications.show(
        TaskNotice(
          taskId: task.id,
          kind: NoticeKind.progress,
          title: task.request.title,
          text: switch (task.status) {
            TaskStatus.queued => l10n.statusQueued,
            TaskStatus.processing => l10n.statusProcessing,
            _ when percent == 0 => l10n.preparing,
            _ => joinFacts([
              l10n.statusRunning,
              '$percent%',
              if (task.eta case final eta?) formatEta(l10n, eta),
            ]),
          },
          channel: l10n.channelProgress,
          percent: processing || waiting ? null : percent,
          actions: {
            NoticeAction.pause: l10n.pause,
            NoticeAction.cancel: l10n.cancel,
          },
        ),
      ),
    );
  }

  void _finished(DownloadTask task, AppLocalizations l10n) {
    final (kind, text, actions) = switch (task.status) {
      TaskStatus.done => (
        NoticeKind.done,
        l10n.notificationDone,
        <NoticeAction, String>{},
      ),
      TaskStatus.failed => (
        NoticeKind.failed,
        '${l10n.statusFailed}: ${friendlyError(l10n, task.error ?? '')}',
        {NoticeAction.retry: l10n.retry},
      ),
      _ => (
        NoticeKind.paused,
        // The system, not the user, paused it: say why.
        task.error == null
            ? l10n.statusPaused
            : friendlyError(l10n, task.error!),
        {NoticeAction.resume: l10n.resume},
      ),
    };
    // Both are sent at once, so nothing that happens next can slip between.
    unawaited(_notifications.dismiss(task.id));
    unawaited(
      _notifications.show(
        TaskNotice(
          taskId: task.id,
          kind: kind,
          title: task.request.title,
          text: text,
          channel: kind == NoticeKind.paused
              ? l10n.channelProgress
              : l10n.channelResults,
          // Tapping the notice must never open a program.
          path: isRiskyExtension(task.request.fileExtension) ? null : task.path,
          actions: actions,
        ),
      ),
    );
  }
}

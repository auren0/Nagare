/// What the system shows and sends while the app is not in front.
library;

enum NoticeKind { progress, paused, done, failed }

enum NoticeAction { pause, resume, cancel, retry }

/// One notification about one task, with its texts already translated.
class TaskNotice {
  const TaskNotice({
    required this.taskId,
    required this.kind,
    required this.title,
    required this.text,
    required this.channel,
    this.percent,
    this.path,
    this.actions = const {},
  });

  final String taskId;
  final NoticeKind kind;
  final String title;
  final String text;

  /// Name of the notification category in the system settings.
  final String channel;

  /// Null shows an indeterminate bar on a progress notice.
  final int? percent;

  /// The finished file, opened by tapping a done notice.
  final String? path;

  /// Buttons with their labels.
  final Map<NoticeAction, String> actions;
}

abstract interface class Notifications {
  Future<void> show(TaskNotice notice);

  /// Removes everything shown for the task.
  Future<void> dismiss(String taskId);

  /// Keeps the process alive while [active] is true.
  Future<void> setActive(bool active, {String text = '', String channel = ''});
}

/// Events that reach the app from the system.
abstract interface class BackgroundListener {
  void onAction(String taskId, NoticeAction action);

  /// Text shared to the app, which may contain a link.
  void onShared(String text);

  /// The system limit for background work ran out.
  void onTimeLimit();
}

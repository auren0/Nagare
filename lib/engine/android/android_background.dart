import 'package:flutter/services.dart';

import '../background.dart';
import 'engine.g.dart';

/// The foreground service, notifications and incoming intents on Android.
class AndroidBackground implements Notifications, BackgroundEvents {
  AndroidBackground({BackgroundHostApi? host})
    : _host = host ?? BackgroundHostApi();

  final BackgroundHostApi _host;
  BackgroundListener? _listener;

  /// Delivers what is waiting and everything that comes later to [listener].
  Future<void> listen(BackgroundListener listener) {
    _listener = listener;
    BackgroundEvents.setUp(this);
    return _guard(_host.ready);
  }

  @override
  Future<void> show(TaskNotice notice) => _guard(
    () => _host.show(
      NoticeMessage(
        taskId: notice.taskId,
        kind: NoticeKindMessage.values.byName(notice.kind.name),
        title: notice.title,
        text: notice.text,
        channel: notice.channel,
        percent: notice.percent,
        path: notice.path,
        buttons: [
          for (final MapEntry(key: action, value: label)
              in notice.actions.entries)
            ActionButton(
              action: NoticeActionMessage.values.byName(action.name),
              label: label,
            ),
        ],
      ),
    ),
  );

  @override
  Future<void> dismiss(String taskId) => _guard(() => _host.dismiss(taskId));

  @override
  Future<void> setActive(
    bool active, {
    String text = '',
    String channel = '',
  }) => _guard(() => _host.setActive(active, text, channel));

  @override
  void onAction(String taskId, NoticeActionMessage action) =>
      _listener?.onAction(taskId, NoticeAction.values.byName(action.name));

  @override
  void onShared(String text) => _listener?.onShared(text);

  @override
  void onTimeLimit() => _listener?.onTimeLimit();

  /// A notification that cannot be shown must not break a download.
  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } on PlatformException catch (_) {}
  }
}

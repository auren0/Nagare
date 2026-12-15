import 'package:flutter_local_notifications_windows/flutter_local_notifications_windows.dart';

import '../background.dart';

/// Toasts for finished and failed downloads. Progress stays in the window.
class WindowsNotifications implements Notifications {
  WindowsNotifications._(this._plugin);

  /// Null if Windows refuses to register the app.
  static Future<WindowsNotifications?> create() async {
    final plugin = FlutterLocalNotificationsWindows();
    try {
      final ready = await plugin.initialize(
        settings: const WindowsInitializationSettings(
          appName: 'Nagare',
          appUserModelId: 'app.nagare.downloader',
          guid: '3f0c8a4e-7d51-4b8a-9c2e-6a1f5d0b7e93',
        ),
      );
      return ready ? WindowsNotifications._(plugin) : null;
    } on Object catch (_) {
      // The app works without toasts.
      return null;
    }
  }

  final FlutterLocalNotificationsWindows _plugin;

  int _id(String taskId) => taskId.hashCode & 0x7fffffff;

  @override
  Future<void> show(TaskNotice notice) async {
    final finished =
        notice.kind == NoticeKind.done || notice.kind == NoticeKind.failed;
    if (!finished) return;
    await _plugin.show(
      id: _id(notice.taskId),
      title: notice.title,
      body: notice.text,
    );
  }

  @override
  Future<void> dismiss(String taskId) => _plugin.cancel(id: _id(taskId));

  @override
  Future<void> setActive(
    bool active, {
    String text = '',
    String channel = '',
  }) async {}
}

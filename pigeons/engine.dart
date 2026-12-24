// Regenerate: dart run pigeon --input pigeons/engine.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'nagare',
    dartOut: 'lib/engine/android/engine.g.dart',
    kotlinOut:
        'android/app/src/main/kotlin/app/nagare/downloader/engine/Engine.g.kt',
    kotlinOptions: KotlinOptions(package: 'app.nagare.downloader.engine'),
  ),
)
@HostApi()
abstract class EngineHostApi {
  /// Unpacks the runtime and updates yt-dlp on the first run.
  @async
  void init();

  @async
  String version();

  @async
  void update();

  /// Runs yt-dlp and returns stdout. [args] are options only.
  @async
  String probe(List<String> args, String url);

  void start(String taskId, List<String> args, String url, bool audio);

  /// Stops the task and keeps partial files.
  void cancel(String taskId);

  void discard(String taskId);

  void discardAllExcept(List<String> keep);

  /// System file picker for a Netscape cookies.txt. False if cancelled.
  @async
  bool importCookies();

  bool hasCookies();

  void deleteCookies();

  void openFile(String uri);

  /// Deletes a published file; true if it is gone. The system may ask first.
  @async
  bool deleteFile(String uri);

  /// Material You colors as ARGB by role name, see SystemColors.kt.
  Map<String, int> systemColors(bool dark);
}

@FlutterApi()
abstract class EngineEvents {
  void onStarted(String taskId);

  /// A line of yt-dlp output produced by our templates.
  void onOutput(String taskId, String line);

  void onDone(String taskId, String uri, int sizeBytes);

  void onFailed(String taskId, String message);
}

enum NoticeKindMessage { progress, paused, done, failed }

enum NoticeActionMessage { pause, resume, cancel, retry }

class ActionButton {
  ActionButton({required this.action, required this.label});

  NoticeActionMessage action;
  String label;
}

class NoticeMessage {
  NoticeMessage({
    required this.taskId,
    required this.kind,
    required this.title,
    required this.text,
    required this.channel,
    required this.buttons,
    this.percent,
    this.path,
  });

  String taskId;
  NoticeKindMessage kind;
  String title;
  String text;
  String channel;
  List<ActionButton> buttons;
  int? percent;
  String? path;
}

/// Notifications, the foreground service and what comes from outside.
@HostApi()
abstract class BackgroundHostApi {
  /// Dart is listening: queued shares and button presses may be sent.
  void ready();

  void show(NoticeMessage notice);

  void dismiss(String taskId);

  /// Runs the foreground service while [active].
  void setActive(bool active, String text, String channel);
}

@FlutterApi()
abstract class BackgroundEvents {
  void onAction(String taskId, NoticeActionMessage action);

  void onShared(String text);

  void onTimeLimit();
}

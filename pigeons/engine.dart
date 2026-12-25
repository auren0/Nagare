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

  /// Kills the yt-dlp of every probe in progress.
  void cancelProbe();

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

  /// Those of [uris] that have no file any more.
  @async
  List<String> missingFiles(List<String> uris);

  /// Material You colors as ARGB by role name, see SystemColors.kt.
  Map<String, int> systemColors(bool dark);

  /// The Python of youtubedl-android, to run gallery-dl with.
  @async
  PythonRuntime pythonRuntime();

  /// Path of a throwaway copy of the cookies; the caller deletes it.
  String? copyCookies();

  /// Copies a finished file into Movies, Music, Pictures or Download, by its
  /// type, each under Nagare, and returns its content URI.
  @async
  String publishFile(String path);

  /// Bytes free on the storage that holds [path].
  int freeSpace(String path);

  /// Shows the system's list of downloads.
  void showDownloads();

  /// The bytes of a published picture.
  @async
  Uint8List readFile(String uri);
}

class PythonRuntime {
  PythonRuntime({
    required this.python,
    required this.environment,
    required this.workRoot,
  });

  String python;
  Map<String, String> environment;

  /// Each task has a directory here; discarding the task removes it.
  String workRoot;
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

enum PlaybackCommandMessage { play, pause, stop, seek, rewind, forward }

class NowPlayingMessage {
  NowPlayingMessage({
    required this.title,
    required this.positionMs,
    required this.durationMs,
    required this.playing,
    required this.speed,
    required this.channel,
    required this.playLabel,
    required this.pauseLabel,
    required this.backLabel,
    required this.forwardLabel,
    this.artist,
    this.artworkUrl,
  });

  String title;
  String? artist;
  String? artworkUrl;
  int positionMs;
  int durationMs;
  bool playing;
  double speed;
  String channel;
  String playLabel;
  String pauseLabel;
  String backLabel;
  String forwardLabel;
}

/// The media session, its notification and foreground service.
@HostApi()
abstract class PlaybackHostApi {
  void update(NowPlayingMessage now);

  void clear();
}

@FlutterApi()
abstract class PlaybackEvents {
  void onControl(PlaybackCommandMessage command, int positionMs);
}

@FlutterApi()
abstract class BackgroundEvents {
  void onAction(String taskId, NoticeActionMessage action);

  void onShared(String text);

  void onTimeLimit();
}

/// The activity on screen: brightness, media volume and picture-in-picture.
@HostApi()
abstract class ScreenHostApi {
  /// 0..1, as the screen looks now.
  double brightness();

  /// For this window only; null gives the choice back to the system.
  void setBrightness(double? value);

  /// The system's media volume, 0..1.
  double volume();

  void setVolume(double value);

  /// While allowed, leaving the app shrinks it into a small window.
  void setPip(bool allowed, double aspectRatio);

  void enterPip();
}

@FlutterApi()
abstract class ScreenEvents {
  void onPipChanged(bool inPip);

  /// The small window was closed, not opened back into the app.
  void onPipDismissed();
}

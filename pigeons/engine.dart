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

  /// System file picker for a Netscape cookies.txt. False if cancelled.
  @async
  bool importCookies();

  bool hasCookies();

  void deleteCookies();

  void openFile(String uri);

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

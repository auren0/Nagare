import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/strings.dart';
import 'app/widgets/local_image.dart';
import 'data/database.dart';
import 'data/library_repository.dart';
import 'data/queue_repository.dart';
import 'data/settings_store.dart';
import 'engine/android/android_background.dart';
import 'engine/android/android_engine.dart';
import 'engine/android/android_file_host.dart';
import 'engine/android/android_gallery_dl.dart';
import 'engine/android/android_media_controls.dart';
import 'engine/android/android_screen_controls.dart';
import 'engine/background.dart';
import 'engine/desktop/desktop_file_host.dart';
import 'engine/desktop/windows_engine.dart';
import 'engine/desktop/windows_notifications.dart';
import 'engine/direct/file_downloader.dart';
import 'engine/direct/routing_engine.dart';
import 'engine/direct/web_client.dart';
import 'engine/engine_provider.dart';
import 'engine/download_engine.dart';
import 'engine/media_controls.dart';
import 'engine/platform_actions.dart';
import 'engine/screen_controls.dart';
import 'features/queue/background_controller.dart';
import 'features/queue/notification_sync.dart';
import 'features/queue/providers.dart';
import 'features/settings/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Manrope'], ofl);
    final mincho = await rootBundle.loadString(
      'assets/fonts/OFL-ShipporiMincho.txt',
    );
    yield LicenseEntryWithLineBreaks(['Shippori Mincho'], mincho);
  });
  final android = defaultTargetPlatform == TargetPlatform.android
      ? AndroidDownloadEngine()
      : null;
  final (windows, windowsActions) = android == null
      ? await createWindowsEngine()
      : (null, null);
  final DownloadEngine engine = android ?? windows!;
  final androidImages = android == null
      ? null
      : AndroidGalleryDl(
          root: Directory(
            '${(await getApplicationSupportDirectory()).path}/gallery-dl',
          ),
        );
  android?.images = androidImages;
  // Gets the engine ready in the background; every engine call waits for it.
  // A failure shows up again in the call that needs the engine.
  unawaited(engine.init().catchError((Object _) {}));

  // Plain files and page scans use our own HTTP, with the same cookies.
  final androidFiles = android == null ? null : AndroidFileHost();
  final web = WebClient(
    cookies: androidFiles?.cookieText ?? windows!.cookies.text,
  );
  final downloader = FileDownloader(
    host:
        androidFiles ??
        DesktopFileHost(data: windows!.data, downloads: windows.downloads),
    web: web,
  );

  final database = AppDatabase();
  final settings = await SettingsStore.open(database);
  final queue = await DriftQueueRepository.open(database);
  final background = android == null ? null : AndroidBackground();
  final Notifications? notifications =
      background ??
      (defaultTargetPlatform == TargetPlatform.windows
          ? await WindowsNotifications.create()
          : null);

  final container = ProviderContainer(
    overrides: [
      downloadEngineProvider.overrideWithValue(
        RoutingEngine(engine, downloader),
      ),
      webClientProvider.overrideWithValue(web),
      engineSetupProvider.overrideWithValue(
        windows?.setup ?? androidImages?.setup,
      ),
      imageEngineProvider.overrideWithValue(windows?.images ?? androidImages),
      if (android != null)
        contentReaderProvider.overrideWithValue(android.readFile),
      platformActionsProvider.overrideWithValue(android ?? windowsActions),
      mediaControlsProvider.overrideWithValue(
        android == null ? null : AndroidMediaControls(),
      ),
      screenControlsProvider.overrideWithValue(
        android == null ? null : AndroidScreenControls(),
      ),
      settingsStoreProvider.overrideWithValue(settings),
      queueRepositoryProvider.overrideWithValue(queue),
      libraryRepositoryProvider.overrideWithValue(
        DriftLibraryRepository(database),
      ),
    ],
  );
  // Listened to here, not in a widget: it must work with no screen at all.
  if (notifications != null) {
    final sync = NotificationSync(
      notifications,
      () => appStrings(container.read(localeProvider)),
    );
    container.listen(queueProvider, sync.apply, fireImmediately: true);
  }
  runApp(
    UncontrolledProviderScope(container: container, child: const NagareApp()),
  );
  unawaited(background?.listen(BackgroundController(container)));
}

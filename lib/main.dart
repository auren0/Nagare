import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/database.dart';
import 'data/library_repository.dart';
import 'data/queue_repository.dart';
import 'data/sample_library.dart';
import 'data/settings_store.dart';
import 'engine/android/android_background.dart';
import 'engine/android/android_engine.dart';
import 'engine/background.dart';
import 'engine/desktop/windows_notifications.dart';
import 'engine/engine_provider.dart';
import 'engine/fake/fake_engine.dart';
import 'engine/platform_actions.dart';
import 'features/queue/background_controller.dart';
import 'features/queue/notification_sync.dart';
import 'features/queue/providers.dart';
import 'features/settings/providers.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Manrope'], ofl);
  });
  // Desktop keeps the fake engine and sample items until stage D.
  final android = defaultTargetPlatform == TargetPlatform.android
      ? AndroidDownloadEngine()
      : null;
  // Unpacks and updates in the background; every engine call waits for it.
  // A failure shows up again in the call that needs the engine.
  if (android != null) unawaited(android.init().catchError((Object _) {}));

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
      downloadEngineProvider.overrideWithValue(android ?? FakeDownloadEngine()),
      platformActionsProvider.overrideWithValue(android),
      settingsStoreProvider.overrideWithValue(settings),
      queueRepositoryProvider.overrideWithValue(queue),
      libraryRepositoryProvider.overrideWithValue(
        android == null
            ? MemoryLibraryRepository(sampleLibrary)
            : DriftLibraryRepository(database),
      ),
    ],
  );
  // Listened to here, not in a widget: it must work with no screen at all.
  if (notifications != null) {
    final sync = NotificationSync(
      notifications,
      () => _strings(container.read(localeProvider)),
    );
    container.listen(queueProvider, sync.apply, fireImmediately: true);
  }
  runApp(
    UncontrolledProviderScope(container: container, child: const NagareApp()),
  );
  unawaited(background?.listen(BackgroundController(container)));
}

/// Texts for notifications, in the language chosen in the app.
AppLocalizations _strings(Locale? chosen) {
  final locale = chosen ?? PlatformDispatcher.instance.locale;
  final supported = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );
  return lookupAppLocalizations(Locale(supported ? locale.languageCode : 'en'));
}

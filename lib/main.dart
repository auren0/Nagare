import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/library_repository.dart';
import 'data/sample_library.dart';
import 'engine/android/android_engine.dart';
import 'engine/engine_provider.dart';
import 'engine/fake/fake_engine.dart';
import 'engine/platform_actions.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Manrope'], ofl);
  });
  // Desktop keeps the fake engine and sample items until stage 5.
  final android = defaultTargetPlatform == TargetPlatform.android
      ? AndroidDownloadEngine()
      : null;
  // Unpacks and updates in the background; every engine call waits for it.
  // A failure shows up again in the call that needs the engine.
  if (android != null) unawaited(android.init().catchError((Object _) {}));
  runApp(
    ProviderScope(
      overrides: [
        downloadEngineProvider.overrideWithValue(
          android ?? FakeDownloadEngine(),
        ),
        platformActionsProvider.overrideWithValue(android),
        libraryRepositoryProvider.overrideWithValue(
          MemoryLibraryRepository(android == null ? sampleLibrary : const []),
        ),
      ],
      child: const NagareApp(),
    ),
  );
}

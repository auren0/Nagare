import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'direct/web_client.dart';
import 'download_engine.dart';
import 'image_engine.dart';

/// For our own reads and downloads; null leaves links to the engine alone.
final webClientProvider = Provider<WebClient?>((ref) => null);

/// Null where picture links are not supported.
final imageEngineProvider = Provider<ImageEngine?>((ref) => null);

/// The first-run download of the desktop tools; null where there is none.
final engineSetupProvider = Provider<ValueListenable<EngineSetup?>?>(
  (ref) => null,
);

/// Overridden at app start with a concrete engine.
final downloadEngineProvider = Provider<DownloadEngine>(
  (ref) => throw UnimplementedError('downloadEngineProvider not overridden'),
);

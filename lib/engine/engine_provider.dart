import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'download_engine.dart';

/// The first-run download of the desktop tools; null where there is none.
final engineSetupProvider = Provider<ValueListenable<EngineSetup?>?>(
  (ref) => null,
);

/// Overridden at app start with a concrete engine.
final downloadEngineProvider = Provider<DownloadEngine>(
  (ref) => throw UnimplementedError('downloadEngineProvider not overridden'),
);

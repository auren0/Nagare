import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'download_engine.dart';

/// Overridden at app start with a concrete engine.
final downloadEngineProvider = Provider<DownloadEngine>(
  (ref) => throw UnimplementedError('downloadEngineProvider not overridden'),
);

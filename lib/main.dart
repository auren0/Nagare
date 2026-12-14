import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/library_repository.dart';
import 'data/sample_library.dart';
import 'engine/engine_provider.dart';
import 'engine/fake/fake_engine.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: [
        downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
        libraryRepositoryProvider.overrideWithValue(
          MemoryLibraryRepository(sampleLibrary),
        ),
      ],
      child: const NagareApp(),
    ),
  );
}

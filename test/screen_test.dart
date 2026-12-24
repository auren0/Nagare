import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/app/app.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/data/sample_library.dart';
import 'package:nagare/data/settings_store.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/engine/fake/fake_engine.dart';
import 'package:nagare/engine/screen_controls.dart';
import 'package:nagare/features/player/providers.dart';
import 'package:nagare/features/player/ui/video_gestures.dart';

import 'fake_player.dart';

class FakeScreen implements ScreenControls {
  double light = 0.5;
  double sound = 0.5;
  bool? resetBrightness;
  bool pipAllowed = false;

  @override
  final ValueNotifier<bool> inPip = ValueNotifier(false);

  @override
  VoidCallback? onPipClosed;

  @override
  Future<double> brightness() async => light;

  @override
  Future<void> setBrightness(double? value) async {
    if (value == null) {
      resetBrightness = true;
    } else {
      light = value;
    }
  }

  @override
  Future<double> volume() async => sound;

  @override
  Future<void> setVolume(double value) async => sound = value;

  @override
  Future<void> setPip({
    required bool allowed,
    required double aspectRatio,
  }) async => pipAllowed = allowed;

  @override
  Future<void> enterPip() async => inPip.value = true;
}

void main() {
  testWidgets('swipes set the levels, the small window follows playback', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final player = FakeMediaPlayer();
    final screen = FakeScreen();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
          libraryRepositoryProvider.overrideWithValue(
            MemoryLibraryRepository(sampleLibrary),
          ),
          settingsStoreProvider.overrideWithValue(SettingsStore()),
          mediaPlayerProvider.overrideWithValue(player),
          screenControlsProvider.overrideWithValue(screen),
        ],
        child: const NagareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mountain river at dawn'));
    await tester.pumpAndSettle();
    expect(screen.pipAllowed, isTrue);

    final picture = tester.getRect(find.byType(VideoGestures));
    // Up on the right is louder, down on the left is darker.
    await tester.dragFrom(
      picture.center + const Offset(80, 100),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(screen.sound, greaterThan(0.6));
    expect(screen.light, 0.5);
    await tester.dragFrom(
      picture.center - const Offset(80, 100),
      const Offset(0, 200),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(screen.light, lessThan(0.4));

    await tester.tap(find.byTooltip('Picture-in-picture'));
    await tester.pump();
    expect(find.byTooltip('Pause'), findsNothing);
    screen.inPip.value = false;
    await tester.pump();
    screen.onPipClosed!();
    await tester.pump();
    expect(player.state.value.playing, isFalse);
    expect(screen.pipAllowed, isFalse);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(screen.resetBrightness, isTrue);
  });
}

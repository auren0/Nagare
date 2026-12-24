import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/app/app.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/data/sample_library.dart';
import 'package:nagare/data/settings_store.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/engine/fake/fake_engine.dart';
import 'package:nagare/features/player/playback_positions.dart';
import 'package:nagare/features/player/providers.dart';
import 'package:nagare/features/player/ui/mini_player.dart';
import 'package:nagare/features/player/ui/video_gestures.dart';

import 'fake_player.dart';

void main() {
  test('the place is kept in the middle and forgotten at the ends', () {
    final positions = PlaybackPositions(SettingsStore());
    const length = Duration(minutes: 4);
    void save(int seconds) =>
        positions.save('a', Duration(seconds: seconds), length);
    save(90);
    expect(positions.read('a'), const Duration(seconds: 90));
    // Nothing loaded yet: keep what was there.
    positions.save('a', Duration.zero, Duration.zero);
    expect(positions.read('a'), const Duration(seconds: 90));
    save(238);
    expect(positions.read('a'), Duration.zero);
    save(90);
    save(2);
    expect(positions.read('a'), Duration.zero);
  });

  testWidgets('keys control the player and the place is resumed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final player = FakeMediaPlayer();
    final settings = SettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
          libraryRepositoryProvider.overrideWithValue(
            MemoryLibraryRepository(sampleLibrary),
          ),
          settingsStoreProvider.overrideWithValue(settings),
          mediaPlayerProvider.overrideWithValue(player),
        ],
        child: const NagareApp(),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> open() async {
      await tester.tap(find.byTooltip('Downloads'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mountain river at dawn'));
      await tester.pumpAndSettle();
    }

    await open();
    expect(player.start, Duration.zero);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.bracketRight);
    await tester.pump();
    expect(player.state.value.position, const Duration(seconds: 20));
    expect(player.state.value.playing, isFalse);
    expect(player.state.value.rate, 1.25);

    // Keys still work after a menu was open.
    await tester.tap(find.byTooltip('Speed'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(player.state.value.playing, isTrue);

    for (final (key, physical, playing) in [
      (LogicalKeyboardKey.mediaPause, PhysicalKeyboardKey.mediaPause, false),
      (LogicalKeyboardKey.mediaPlay, PhysicalKeyboardKey.mediaPlay, true),
      // A second "play" must not pause.
      (LogicalKeyboardKey.mediaPlay, PhysicalKeyboardKey.mediaPlay, true),
      (LogicalKeyboardKey.mediaStop, PhysicalKeyboardKey.mediaStop, false),
    ]) {
      await tester.sendKeyEvent(key, physicalKey: physical);
      await tester.pump();
      expect(player.state.value.playing, playing, reason: key.debugName);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.space);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Exit fullscreen'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Fullscreen'), findsOneWidget);

    // Back to Downloads: it plays on in the mini-player.
    final path = player.path;
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(player.path, path);
    expect(find.byTooltip('Stop playback'), findsOneWidget);
    await tester.sendKeyEvent(
      LogicalKeyboardKey.mediaPause,
      physicalKey: PhysicalKeyboardKey.mediaPause,
    );
    await tester.pump();
    expect(player.state.value.playing, isFalse);

    // A tap on the bar goes back without starting over.
    await tester.tap(
      find.descendant(
        of: find.byType(MiniPlayer),
        matching: find.text('Mountain river at dawn'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Fullscreen'), findsOneWidget);
    expect(player.state.value.position, const Duration(seconds: 20));

    // A double tap on a side of the picture jumps.
    final picture = tester.getRect(find.byType(VideoGestures));
    for (final (at, seconds) in [
      (picture.centerRight - const Offset(40, 0), 30),
      (picture.centerLeft + const Offset(40, 0), 20),
    ]) {
      await tester.tapAt(at);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(at);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(player.state.value.position, Duration(seconds: seconds));
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    // Stopping it forgets nothing.
    await tester.tap(find.byTooltip('Stop playback'));
    await tester.pumpAndSettle();
    expect(player.path, isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await open();
    expect(player.start, const Duration(seconds: 20));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/features/player/media_player.dart';
import 'package:nagare/features/player/ui/player_controls.dart';
import 'package:nagare/l10n/app_localizations.dart';

import 'fake_player.dart';

void main() {
  for (final width in [320.0, 360.0, 411.0, 1200.0]) {
    testWidgets('play stays in the middle at $width', (tester) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final player = FakeMediaPlayer();
      // The widest case: subtitles add a button on one side.
      player.state.value = player.state.value.copyWith(
        subtitles: const [SubtitleOption('1')],
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            // At the bottom, as in the player: the volume popup opens above.
            body: Align(
              alignment: Alignment.bottomCenter,
              child: PlayerControls(player: player, onFullscreen: () {}),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getCenter(find.byTooltip('Play')).dx, width / 2);
      // Round, not squashed by the compact buttons around it.
      final play = tester.getSize(find.byTooltip('Play'));
      expect(play.width, play.height);
      expect(play.width, greaterThanOrEqualTo(56));
      // The same room on both sides of play.
      final playAt = tester.getRect(find.byTooltip('Play'));
      final back = tester.getRect(find.byTooltip('Back 10 seconds'));
      final next = tester.getRect(find.byTooltip('Forward 10 seconds'));
      expect(playAt.left - back.right, greaterThanOrEqualTo(16));
      expect(next.left - playAt.right, playAt.left - back.right);
      final volume = tester.getRect(find.byTooltip('Volume'));
      final full = tester.getRect(find.byTooltip('Fullscreen'));
      expect(full.left - volume.right, greaterThanOrEqualTo(8));
      expect(width - full.right, greaterThanOrEqualTo(8));

      await tester.tap(find.byTooltip('Volume'));
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsNWidgets(2));
      await tester.tap(find.byTooltip('Mute'));
      await tester.pumpAndSettle();
      expect(player.state.value.volume, 0);
    });
  }
}

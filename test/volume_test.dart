import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/features/player/ui/volume_button.dart';
import 'package:nagare/l10n/app_localizations.dart';

import 'fake_player.dart';

Future<FakeMediaPlayer> _open(WidgetTester tester, double volume) async {
  final player = FakeMediaPlayer();
  player.state.value = player.state.value.copyWith(volume: volume);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate],
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: VolumeButton(player: player),
        ),
      ),
    ),
  );
  await tester.tap(find.byTooltip('Volume'));
  await tester.pumpAndSettle();
  return player;
}

double _volume(FakeMediaPlayer player) => player.state.value.volume;

/// The middle of the drawn thumb: the end of the slider's track.
Offset _thumb(WidgetTester tester, {required bool top}) {
  // Turned a quarter to the left, so its right end is at the top.
  final slider = tester.getRect(find.byType(Slider));
  final padding = tester.widget<Slider>(find.byType(Slider)).padding!;
  final end = padding.horizontal / 2;
  return Offset(slider.center.dx, top ? slider.top + end : slider.bottom - end);
}

void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('the thumb at 100 can be dragged down ($kind)', (tester) async {
      final player = await _open(tester, 100);
      // Grabbed a little above its middle, as a finger would.
      final gesture = await tester.startGesture(
        _thumb(tester, top: true) - const Offset(0, 16),
        kind: kind,
      );
      await gesture.moveBy(const Offset(0, 40));
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(_volume(player), lessThan(80));
      // The number follows while the pointer is still down.
      expect(find.text('${_volume(player).round()}'), findsOneWidget);
      await gesture.up();
    });

    testWidgets('the thumb at 0 can be dragged up ($kind)', (tester) async {
      final player = await _open(tester, 0);
      final gesture = await tester.startGesture(
        _thumb(tester, top: false) + const Offset(0, 16),
        kind: kind,
      );
      await gesture.moveBy(const Offset(0, -40));
      await gesture.moveBy(const Offset(0, -40));
      await gesture.up();
      expect(_volume(player), greaterThan(20));
    });
  }

  testWidgets('a tap on the track and the mouse wheel set it', (tester) async {
    final player = await _open(tester, 100);
    await tester.tapAt(tester.getCenter(find.byType(Slider)));
    await tester.pump();
    expect(_volume(player), closeTo(50, 1));
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(Slider)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
    await tester.pump();
    expect(_volume(player), closeTo(55, 1));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
    await tester.pump();
    expect(_volume(player), closeTo(45, 1));
  });
}

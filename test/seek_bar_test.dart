import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/features/player/ui/seek_bar.dart';

Widget _bar(Duration position, Duration duration) => MaterialApp(
  home: Scaffold(
    body: SeekBar(
      position: position,
      duration: duration,
      onScrub: (_) {},
      onSeek: (_) {},
    ),
  ),
);

void main() {
  const times = [
    Duration(seconds: 9),
    Duration(minutes: 9, seconds: 59),
    Duration(minutes: 10),
    Duration(hours: 1),
  ];

  for (final length in [
    const Duration(seconds: 45),
    const Duration(minutes: 12),
    const Duration(hours: 1, minutes: 30),
  ]) {
    testWidgets('the slider keeps its place in a file of $length', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // A phone upright and the narrowest and widest Windows windows.
      for (final width in [360.0, 480.0, 1280.0]) {
        tester.view.physicalSize = Size(width, 600);
        Rect? first;
        for (final time in times.where((time) => time <= length)) {
          await tester.pumpWidget(_bar(Duration.zero, length));
          first ??= tester.getRect(find.byType(Slider));
          await tester.pumpWidget(_bar(time, length));
          expect(tester.getRect(find.byType(Slider)), first, reason: '$time');
        }
      }
    });
  }
}

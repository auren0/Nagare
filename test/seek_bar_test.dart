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
      Rect? first;
      for (final time in times.where((time) => time <= length)) {
        await tester.pumpWidget(_bar(Duration.zero, length));
        first ??= tester.getRect(find.byType(Slider));
        await tester.pumpWidget(_bar(time, length));
        expect(tester.getRect(find.byType(Slider)), first, reason: '$time');
      }
    });
  }
}

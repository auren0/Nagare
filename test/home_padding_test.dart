import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/features/queue/ui/task_card.dart';
import 'package:nagare/features/queue/ui/task_menu.dart';

import 'app_test.dart';

/// Scrolls to the end and checks that nothing of [card] is under the buttons.
Future<void> expectClear(WidgetTester tester, Finder card) async {
  final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
  list.position.jumpTo(list.position.maxScrollExtent);
  await tester.pumpAndSettle();
  final buttons = tester.getRect(find.byTooltip('Paste')).top;
  expect(tester.getRect(card).bottom, lessThanOrEqualTo(buttons - 16));
}

void main() {
  // The phone with its navigation bar, and the Windows window's limits.
  for (final (size, inset) in [
    (const Size(400, 800), 48.0),
    (const Size(480, 600), 0.0),
    (const Size(1280, 800), 0.0),
  ]) {
    testWidgets('the last card scrolls above the buttons at $size', (
      tester,
    ) async {
      tester.view.padding = FakeViewPadding(bottom: inset);
      tester.view.viewPadding = FakeViewPadding(bottom: inset);
      await pumpApp(tester, size: size, empty: true);
      await expectClear(tester, find.textContaining('Paste a link'));

      for (var count = 1; count <= 5; count++) {
        final list = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        list.position.jumpTo(0);
        await tester.pumpAndSettle();
        await openSheet(tester, 'https://example.com/$count');
        await tapAndSettle(tester, find.text('Start download'));
        await finish(tester);
        if (count != 1 && count != 5) continue;
        await expectClear(tester, find.byType(TaskCard).last);
        await expectClear(tester, find.byType(TaskMenu).last);
      }

      // The mini-player takes the bottom of the screen; the rule still holds.
      await tapAndSettle(tester, find.byTooltip('Play').last);
      await tapAndSettle(tester, find.byType(BackButton));
      await expectClear(tester, find.byType(TaskCard).last);
    });
  }
}

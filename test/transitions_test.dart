import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/app.dart';
import 'package:nagare/app/widgets/item_transitions.dart';
import 'package:nagare/app/widgets/slot_grid.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/engine/fake/fake_engine.dart';
import 'package:nagare/features/player/providers.dart';

import 'fake_player.dart';

LibraryItem _item(String id, String title, MediaKind kind) => LibraryItem(
  id: id,
  title: title,
  kind: kind,
  addedAt: DateTime(2026, 1, int.parse(id)),
);

Widget _list(List<String> items, {bool still = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Scaffold(
      body: AnimatedItems(
        items: items,
        id: (item) => item,
        builder: (context, entries, list) => Column(
          children: [
            for (final entry in entries)
              list.row(entry, SizedBox(height: 40, child: Text(entry.item))),
          ],
        ),
      ),
    ),
  ),
);

Future<MemoryLibraryRepository> _downloads(WidgetTester tester) async {
  final library = MemoryLibraryRepository([
    _item('1', 'A song', MediaKind.audio),
    _item('2', 'A film', MediaKind.video),
    _item('3', 'Another song', MediaKind.audio),
  ]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mediaPlayerProvider.overrideWithValue(FakeMediaPlayer()),
        downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
        libraryRepositoryProvider.overrideWithValue(library),
      ],
      child: const NagareApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Downloads'));
  await tester.pumpAndSettle();
  return library;
}

Future<void> _partly(WidgetTester tester) async {
  // The change arrives, the animation starts, then it is partly done.
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('an item leaves the list after the animation', (tester) async {
    await tester.pumpWidget(_list(['a', 'b', 'c']));
    await tester.pumpWidget(_list(['a', 'c']));
    await _partly(tester);
    expect(find.text('b'), findsOneWidget);
    final moving = tester.getTopLeft(find.text('c')).dy;
    expect(moving, lessThan(80));
    expect(moving, greaterThan(40));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsNothing);
    expect(tester.getTopLeft(find.text('c')).dy, 40);
  });

  testWidgets('an item that comes back unfolds again', (tester) async {
    await tester.pumpWidget(_list(['a', 'b']));
    await tester.pumpWidget(_list(['a']));
    await _partly(tester);
    await tester.pumpWidget(_list(['a', 'b']));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);
  });

  testWidgets('nothing moves if the system removes animations', (tester) async {
    await tester.pumpWidget(_list(['a', 'b'], still: true));
    await tester.pumpWidget(_list(['b'], still: true));
    expect(find.text('a'), findsNothing);
  });

  testWidgets('a chip gains a mark and the list folds to match', (
    tester,
  ) async {
    await _downloads(tester);
    final chip = find.widgetWithText(FilterChip, 'Audio');
    final mark = find.byIcon(FluentIcons.checkmark_16_filled);
    final width = tester.getSize(chip).width;
    expect(mark, findsNothing);
    await tester.tap(chip);
    await _partly(tester);
    expect(tester.widget<FilterChip>(chip).selected, isTrue);
    expect(tester.getSize(chip).width, greaterThan(width));
    expect(find.text('A film'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(mark, findsOneWidget);
    expect(find.text('A film'), findsNothing);

    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(mark, findsNothing);
    expect(tester.getSize(chip).width, width);
    expect(find.text('A film'), findsOneWidget);
  });

  testWidgets('a sort order is marked in the menu and the rows slide', (
    tester,
  ) async {
    await _downloads(tester);
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    // Newest first: "Another song", "A film", "A song".
    final first = top('Another song');
    await tester.tap(find.byTooltip('Sort'));
    await tester.pumpAndSettle();
    // Its own icon stays; the mark is apart from it.
    expect(find.byIcon(FluentIcons.clock_20_regular), findsOneWidget);
    await tester.tap(find.text('Oldest first'));
    await tester.pumpAndSettle();
    expect(find.text('Oldest first'), findsNothing);
    expect(top('A song'), first);
    expect(top('Another song'), greaterThan(first));
  });

  testWidgets('rows slide to their place and new ones unfold', (tester) async {
    final library = await _downloads(tester);
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    final newest = top('Another song');
    final oldest = top('A song');
    await library.add(_item('4', 'New one', MediaKind.video));
    await _partly(tester);
    expect(top('Another song'), greaterThan(newest));
    await tester.pumpAndSettle();
    expect(top('New one'), newest);
    expect(top('A song'), greaterThan(oldest));
  });

  testWidgets('a card slides over from the other column', (tester) async {
    Widget grid(List<double> presence) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 600,
          child: SlotGrid(
            presence: presence,
            minColumn: 280,
            maxWidth: 420,
            gap: 12,
            children: [
              for (final name in ['a', 'b', 'c'])
                SizedBox(height: 100, child: Text(name)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(grid([1, 1, 1]));
    expect(tester.getTopLeft(find.text('c')), const Offset(0, 100));
    await tester.pumpWidget(grid([0.5, 1, 1]));
    expect(tester.getTopLeft(find.text('c')), const Offset(153, 50));
    await tester.pumpWidget(grid([0, 1, 1]));
    expect(tester.getTopLeft(find.text('c')), const Offset(306, 0));
    expect(tester.getSize(find.byType(SlotGrid)).height, 100);
  });
}

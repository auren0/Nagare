import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/app.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/data/sample_library.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/engine/fake/fake_engine.dart';

const tick = Duration(milliseconds: 10);

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  bool empty = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        downloadEngineProvider.overrideWithValue(
          FakeDownloadEngine(tick: tick),
        ),
        libraryRepositoryProvider.overrideWithValue(
          MemoryLibraryRepository(empty ? const [] : sampleLibrary),
        ),
      ],
      child: const NagareApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('narrow screen uses a bottom bar', (tester) async {
    await pumpApp(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('wide screen uses a rail and switches screens', (tester) async {
    await pumpApp(tester, size: const Size(1200, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.text('Queue'));
    await tester.pumpAndSettle();
    expect(find.text('No downloads'), findsOneWidget);
  });

  testWidgets('library shows items and opens the player', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Mountain river at dawn'));
    await tester.pumpAndSettle();
    expect(find.text('The player is not ready yet'), findsOneWidget);
  });

  testWidgets('empty library', (tester) async {
    await pumpApp(tester, empty: true);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('a link goes through the queue into the library', (tester) async {
    await pumpApp(tester, empty: true);
    await tester.tap(find.text('Paste a link'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://example.com/v');
    await tester.tap(find.text('Find'));
    await tester.pump(tick);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Download'));
    await tester.tap(find.text('Download'));
    for (var i = 0; i < 25; i++) {
      await tester.pump(tick);
    }
    await tester.pumpAndSettle();
    expect(find.text('Sample video'), findsOneWidget);
  });

  testWidgets('invalid link is rejected', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Paste a link'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '--exec rm');
    await tester.tap(find.text('Find'));
    await tester.pump();
    expect(
      find.text('Enter a link that starts with http:// or https://'),
      findsOneWidget,
    );
  });
}

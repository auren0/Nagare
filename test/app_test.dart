import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/app.dart';
import 'package:nagare/app/widgets/source_logo.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/engine/image_engine.dart';
import 'package:nagare/core/utils/source_name.dart';
import 'package:nagare/data/library_repository.dart';

import 'sample_library.dart';

import 'package:nagare/engine/engine_provider.dart';

import 'fake_engine.dart';

import 'package:nagare/features/player/providers.dart';

import 'fake_player.dart';

const tick = Duration(milliseconds: 10);

class FakeImageEngine implements ImageEngine {
  @override
  bool installed = false;

  @override
  int get megabytes => 1;

  @override
  Future<void> install() async => installed = true;

  @override
  Future<void> update() async {}

  @override
  Future<ImageSet> probeImages(String url) async =>
      ImageSet(url: url, title: 'Cat', count: 2);

  @override
  Future<void> cancelProbe() async {}
}

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  bool empty = false,
  ImageEngine? images,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mediaPlayerProvider.overrideWithValue(FakeMediaPlayer()),
        imageEngineProvider.overrideWithValue(images),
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

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Runs the fake engine to the end of a download.
Future<void> finish(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(tick);
  }
  await tester.pumpAndSettle();
}

Future<void> openSheet(WidgetTester tester, String url) async {
  await tester.enterText(find.byType(TextField), url);
  await tapAndSettle(tester, find.byTooltip('Download'));
}

void main() {
  test('site names for the filter chips', () {
    expect(sourceName('https://www.youtube.com/watch?v=1'), 'YouTube');
    expect(sourceName('https://vm.tiktok.com/x'), 'TikTok');
    expect(sourceName('https://www.example.com/v'), 'example.com');
    expect(sourceName('https://notyoutube.com/v'), 'notyoutube.com');
    expect(sourceName('nonsense'), isNull);
    for (final link in [
      'https://pin.it/abc',
      'https://ru.pinterest.com/pin/1/',
      'https://www.pinterest.co.uk/pin/1/',
      'https://pinterest.de/pin/1/',
    ]) {
      expect(sourceName(link), 'Pinterest', reason: link);
    }
    expect(sourceName('https://pinterest.example.com/'), isNot('Pinterest'));
  });

  test('brand logos belong to recognised sites', () {
    expect(knownSources.keys, containsAll(sourceBrands.keys));
    expect(knownSources.keys.toSet().difference(sourceBrands.keys.toSet()), {
      'Rutube',
      'Streamable',
    });
  });

  testWidgets('pictures are off until switched on, then open in the viewer', (
    tester,
  ) async {
    await pumpApp(tester, empty: true, images: FakeImageEngine());
    await openSheet(tester, 'https://example.com/picture');
    await tapAndSettle(tester, find.text('Start download'));
    await tester.pump(tick);
    await tester.pumpAndSettle();
    expect(find.textContaining('For pictures, turn on'), findsOneWidget);
    await tapAndSettle(tester, find.text('Cancel'));

    await tapAndSettle(tester, find.byTooltip('Settings'));
    await tapAndSettle(tester, find.text('General'));
    await tapAndSettle(tester, find.text('Download pictures'));
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, find.byType(BackButton));

    await openSheet(tester, 'https://example.com/picture');
    await tapAndSettle(tester, find.text('Start download'));
    await finish(tester);
    await tapAndSettle(tester, find.byTooltip('View'));
    expect(find.text('1 / 2'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Next'));
    expect(find.text('Cat (2)'), findsOneWidget);
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, find.byTooltip('Downloads'));
    await tapAndSettle(tester, find.widgetWithText(FilterChip, 'Images'));
    expect(find.text('Cat (2)'), findsOneWidget);
  });

  testWidgets('the link field shows the logo of the site', (tester) async {
    await pumpApp(tester, empty: true);
    await tester.enterText(find.byType(TextField), 'https://youtu.be/abc');
    await tester.pump();
    expect(find.byType(SourceLogo), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'https://example.com/v');
    await tester.pump();
    expect(find.byType(SourceLogo), findsNothing);
  });

  testWidgets('downloads are filtered and open the player', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.byTooltip('Downloads'));
    expect(find.text('Mountain river at dawn'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(FilterChip, 'Audio'));
    expect(find.text('Mountain river at dawn'), findsNothing);
    await tapAndSettle(tester, find.text('Rain on a tin roof'));
    expect(find.byTooltip('Pause'), findsOneWidget);
  });

  testWidgets('a link goes through the queue into downloads', (tester) async {
    await pumpApp(tester, empty: true);
    await openSheet(tester, 'https://example.com/v');
    await tapAndSettle(tester, find.text('Start download'));
    await finish(tester);
    expect(find.text('Done'), findsOneWidget);
    // The line starts with the logo, a placeholder in its plain text.
    expect(
      find.textContaining('example.com · 1080p MP4 · 48 MB'),
      findsOneWidget,
    );
    expect(find.text('4:12'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Play'));
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tapAndSettle(tester, find.byType(BackButton));
    // It plays on under the other screens until it is stopped.
    await tapAndSettle(tester, find.byTooltip('Stop playback'));
    await tapAndSettle(tester, find.byTooltip('Downloads'));
    expect(find.text('Sample video'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'example.com'), findsOneWidget);
  });

  testWidgets('custom format asks for quality', (tester) async {
    await pumpApp(tester, empty: true);
    await openSheet(tester, 'https://example.com/v');
    await tapAndSettle(tester, find.text('Custom'));
    await tapAndSettle(tester, find.text('Start download'));
    await tapAndSettle(tester, find.text('2160p'));
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Download'));
    expect(find.text('Sample video'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a playlist is confirmed before downloading', (tester) async {
    await pumpApp(tester, empty: true);
    await openSheet(tester, 'https://example.com/list');
    await tapAndSettle(tester, find.text('Start download'));
    expect(find.text('3 of 3 selected'), findsOneWidget);
  });

  testWidgets('invalid link is rejected', (tester) async {
    await pumpApp(tester);
    await openSheet(tester, '--exec rm');
    expect(
      find.text('Enter a link that starts with http:// or https://'),
      findsOneWidget,
    );
    expect(find.text('Start download'), findsNothing);
  });

  testWidgets('settings pages open, on a wide screen too', (tester) async {
    await pumpApp(tester, size: const Size(1200, 800));
    await tapAndSettle(tester, find.byTooltip('Settings'));
    for (final title in [
      'General',
      'Format',
      'Network',
      'Look and language',
      'About',
    ]) {
      await tapAndSettle(tester, find.text(title));
      await tapAndSettle(tester, find.byType(BackButton));
    }
  });
}

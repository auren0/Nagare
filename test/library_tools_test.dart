import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/app.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/data/database.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/data/queue_repository.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/engine/fake/fake_engine.dart';
import 'package:nagare/engine/platform_actions.dart';
import 'package:nagare/features/add_link/ui/playlist_step.dart';
import 'package:nagare/features/library/library_view.dart';
import 'package:nagare/features/player/providers.dart';
import 'package:nagare/l10n/app_localizations.dart';

import 'fake_player.dart';

class _Actions implements PlatformActions {
  @override
  Future<Set<String>> missingFiles(List<String> paths) async => {
    for (final path in paths)
      if (path.contains('gone')) path,
  };

  @override
  dynamic noSuchMethod(Invocation invocation) async => false;
}

LibraryItem _item(String id, {String? title, int size = 0, int day = 1}) =>
    LibraryItem(
      id: id,
      title: title ?? id,
      kind: MediaKind.video,
      addedAt: DateTime(2026, 1, day),
      sizeBytes: size,
      path: '/files/$id',
    );

void main() {
  test('search and sort the library', () {
    final items = [
      _item('a', title: 'Zebra', size: 1),
      _item('b', title: 'apple', size: 3, day: 2),
    ];
    List<String> ids(LibrarySort sort, [String query = '']) => [
      for (final item in arrangeLibrary(items, sort: sort, query: query))
        item.id,
    ];
    expect(ids(LibrarySort.newest), ['b', 'a']);
    expect(ids(LibrarySort.oldest), ['a', 'b']);
    expect(ids(LibrarySort.name), ['b', 'a']);
    expect(ids(LibrarySort.largest), ['b', 'a']);
    expect(ids(LibrarySort.newest, ' ZEB'), ['a']);
  });

  test('a typed title and the playlist are kept', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final library = DriftLibraryRepository(db);
    // Looks like an id, which would otherwise be replaced.
    await library.add(_item('a').renamedTo('12345678901234567890'));
    expect((await library.all()).single.title, '12345678901234567890');

    final queue = await DriftQueueRepository.open(db);
    await queue.save(
      const DownloadTask(
        request: DownloadRequest(
          id: '1',
          url: 'u',
          title: 't',
          playlistId: 'p',
          playlistTitle: 'Mix',
        ),
      ),
    );
    final saved = (await DriftQueueRepository.open(db)).initial.single;
    expect(saved.request.playlistId, 'p');
    expect(saved.request.playlistTitle, 'Mix');
  });

  testWidgets('a playlist is chosen from, then shown with a summary', (
    tester,
  ) async {
    const playlist = PlaylistInfo(
      url: 'u',
      title: 'Mix',
      entries: [
        PlaylistEntry(url: 'https://x/1', title: 'One'),
        PlaylistEntry(url: 'https://x/2', title: 'Two'),
        PlaylistEntry(url: 'https://x/3', title: 'Three'),
      ],
    );
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PlaylistStep(playlist: playlist, kind: MediaKind.video),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Select none'));
    await tester.pump();
    expect(find.text('0 of 3 selected'), findsOneWidget);
    await tester.tap(find.text('Select all'));
    await tester.pump();
    await tester.tap(find.text('2. Two'));
    await tester.pump();
    expect(find.text('2 of 3 selected'), findsOneWidget);
    expect(find.text('Download (2)'), findsOneWidget);
  });

  testWidgets('missing files are marked and cleaned up in one tap', (
    tester,
  ) async {
    final library = MemoryLibraryRepository([
      _item('here', title: 'Kept'),
      _item('gone', title: 'Lost'),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mediaPlayerProvider.overrideWithValue(FakeMediaPlayer()),
          downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
          libraryRepositoryProvider.overrideWithValue(library),
          platformActionsProvider.overrideWithValue(_Actions()),
        ],
        child: const NagareApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Downloads'));
    await tester.pumpAndSettle();
    expect(find.text('The file no longer exists'), findsOneWidget);
    expect(find.text('1 file is missing'), findsOneWidget);
    await tester.tap(find.text('Clean up'));
    // The row and the banner are still there while they fold away.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Lost'), findsOneWidget);
    expect(find.text('1 file is missing'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Lost'), findsNothing);
    expect(find.text('Kept'), findsOneWidget);
    expect(find.text('1 file is missing'), findsNothing);
    expect(find.text('Removed 1 missing entry'), findsOneWidget);
    expect((await library.all()).single.id, 'here');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Removed 1 missing entry'), findsNothing);
    expect(find.text('Lost'), findsOneWidget);
    expect(find.text('1 file is missing'), findsOneWidget);
    expect(await library.all(), hasLength(2));

    // A second one is counted, and the close button closes the toast.
    await library.add(_item('gone2', title: 'Also lost'));
    await tester.pumpAndSettle();
    expect(find.text('2 files are missing'), findsOneWidget);
    await tester.tap(find.text('Clean up'));
    await tester.pumpAndSettle();
    expect(find.text('Removed 2 missing entries'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Removed 2 missing entries'), findsNothing);
  });
}

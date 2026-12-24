import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/app.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/data/database.dart';
import 'package:nagare/data/library_repository.dart';
import 'package:nagare/data/sample_library.dart';
import 'package:nagare/engine/desktop/cookie_store.dart';
import 'package:nagare/engine/desktop/desktop_actions.dart';
import 'package:nagare/engine/desktop/recycle_bin.dart';
import 'package:nagare/engine/download_engine.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/engine/fake/fake_engine.dart';
import 'package:nagare/engine/platform_actions.dart';
import 'package:nagare/features/library/remover.dart';
import 'package:nagare/features/player/providers.dart';

import 'fake_player.dart';

class FakeActions implements PlatformActions {
  final deleted = <String>[];
  bool refuse = false;

  @override
  Future<Set<String>> missingFiles(List<String> paths) async => {};

  @override
  Future<bool> deleteFile(String path) async {
    if (refuse) return false;
    deleted.add(path);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

LibraryItem withPath(LibraryItem item) => LibraryItem(
  id: item.id,
  title: item.title,
  kind: item.kind,
  addedAt: item.addedAt,
  path: 'C:/nowhere/${item.id}.mp4',
);

void main() {
  final items = sampleLibrary.map(withPath).toList();

  group('remover', () {
    late MemoryLibraryRepository repository;
    late FakeActions actions;
    late ProviderContainer container;

    setUp(() {
      repository = MemoryLibraryRepository(items);
      actions = FakeActions();
      container = ProviderContainer(
        overrides: [
          downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
          libraryRepositoryProvider.overrideWithValue(repository),
          platformActionsProvider.overrideWithValue(actions),
        ],
      );
      addTearDown(container.dispose);
    });

    Future<List<String>> ids() async =>
        (await repository.watch().first).map((item) => item.id).toList();

    Future<int> remove(String id, {required bool files}) =>
        container.read(downloadRemoverProvider).remove({id}, files: files);

    test('from the list only keeps the file', () async {
      expect(await remove(items.first.id, files: false), 0);
      expect(actions.deleted, isEmpty);
      expect(await ids(), isNot(contains(items.first.id)));
    });

    test('with the file deletes both', () async {
      expect(await remove(items.first.id, files: true), 0);
      expect(actions.deleted, [items.first.path]);
      expect(await ids(), isNot(contains(items.first.id)));
    });

    test('a refused deletion keeps the record', () async {
      actions.refuse = true;
      expect(await remove(items.first.id, files: true), 1);
      expect(await ids(), contains(items.first.id));
    });
  });

  group('windows', () {
    final actions = DesktopActions(
      CookieStore(Directory.systemTemp),
      recycle: (_) => false,
    );

    test('a missing file counts as deleted', () async {
      expect(await actions.deleteFile('C:/nagare/no such file'), isTrue);
    });

    test('a refusal of the shell is an error', () async {
      final folder = await Directory.systemTemp.createTemp('nagare');
      addTearDown(() => folder.delete(recursive: true));
      final file = await File('${folder.path}/a.txt').create();
      expect(actions.deleteFile(file.path), throwsA(isA<EngineException>()));
    });

    test('the file goes to the Recycle Bin', () async {
      final folder = await Directory.systemTemp.createTemp('nagare');
      addTearDown(() => folder.delete(recursive: true));
      final file = await File('${folder.path}/nagare test ё.txt').create();
      expect(recycleFile(file.path), isTrue);
      expect(file.existsSync(), isFalse);
    }, skip: !Platform.isWindows);
  });

  test('the database forgets a removed file', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftLibraryRepository(database);
    await repository.add(items.first);
    await repository.add(items.last);
    await repository.remove(items.first.id);
    expect((await repository.all()).map((i) => i.id), [items.last.id]);
  });

  group('screens', () {
    Future<void> pumpDownloads(WidgetTester tester, FakeActions actions) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mediaPlayerProvider.overrideWithValue(FakeMediaPlayer()),
            downloadEngineProvider.overrideWithValue(FakeDownloadEngine()),
            libraryRepositoryProvider.overrideWithValue(
              MemoryLibraryRepository(items),
            ),
            platformActionsProvider.overrideWithValue(actions),
          ],
          child: const NagareApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Downloads'));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('one file is deleted from its menu', (tester) async {
      final actions = FakeActions();
      await pumpDownloads(tester, actions);
      await tap(tester, find.byTooltip('More').first);
      await tap(tester, find.text('Delete'));
      await tap(tester, find.text('Delete the file too'));
      expect(actions.deleted, hasLength(1));
      expect(find.text(items.first.title), findsNothing);
    });

    testWidgets('several files are removed at once', (tester) async {
      final actions = FakeActions();
      await pumpDownloads(tester, actions);
      await tester.longPress(find.text(items[0].title));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Select all'));
      expect(find.text('${items.length} selected'), findsWidgets);
      await tap(tester, find.byTooltip('Delete'));
      await tap(tester, find.text('Remove from the list only'));
      expect(actions.deleted, isEmpty);
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('a home card is deleted from both lists', (tester) async {
      await pumpDownloads(tester, FakeActions());
      await tap(tester, find.byType(BackButton));
      await tester.enterText(find.byType(TextField), 'https://example.com/v');
      await tap(tester, find.byTooltip('Download'));
      await tap(tester, find.text('Start download'));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('More'));
      await tap(tester, find.text('Delete'));
      await tap(tester, find.text('Remove from the list only'));
      expect(find.text('Sample video'), findsNothing);
      await tap(tester, find.byTooltip('Downloads'));
      expect(find.text('Sample video'), findsNothing);
    });
  });
}

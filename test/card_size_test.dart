import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/theme.dart';
import 'package:nagare/app/widgets/media_text.dart';
import 'package:nagare/app/widgets/source_logo.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/features/library/ui/video_row.dart';
import 'package:nagare/features/queue/ui/task_card.dart';
import 'package:nagare/features/queue/ui/task_grid.dart';
import 'package:nagare/l10n/app_localizations.dart';

const _long =
    'A very long title that certainly does not fit into two lines of a card, '
    'however wide the window happens to be, and then goes on for a while more';

DownloadTask _task(
  String id, {
  String title = 'Short',
  String? uploader = 'Someone',
  TaskStatus status = TaskStatus.done,
  String? error,
}) => DownloadTask(
  request: DownloadRequest(
    id: id,
    url: 'https://youtu.be/$id',
    title: title,
    uploader: uploader,
  ),
  status: status,
  error: error,
);

Widget _app(Widget child) => ProviderScope(
  child: MaterialApp(
    theme: buildTheme(Brightness.dark),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets('all download cards have the same size', (tester) async {
    final tasks = [
      _task('1'),
      _task('2', title: _long, uploader: _long),
      _task('3', uploader: null),
      _task('4', title: '流れ 🎬 中文标题'),
      _task('5', status: TaskStatus.running),
      _task('6', status: TaskStatus.failed, error: 'ERROR: $_long'),
      _task('7', status: TaskStatus.paused, error: 'HTTP Error 403'),
    ];
    for (final width in [360.0, 600.0, 720.0, 1100.0]) {
      tester.view
        ..physicalSize = Size(width, 4000)
        ..devicePixelRatio = 1;
      await tester.pumpWidget(_app(TaskGrid(tasks: tasks)));
      await tester.pump();
      final sizes = {
        for (final element in find.byType(TaskCard).evaluate())
          (element.renderObject! as RenderBox).size,
      };
      expect(sizes, hasLength(1), reason: 'width $width: $sizes');
    }
    addTearDown(tester.view.reset);
  });

  testWidgets('author and source sit at the bottom of the text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        TaskGrid(
          tasks: [
            _task('1'),
            _task('2', title: _long),
            _task('3', uploader: null),
          ],
        ),
      ),
    );
    final blocks = find.byType(MediaText);
    Finder inBlock(int i, Finder what) =>
        find.descendant(of: blocks.at(i), matching: what);
    for (var i = 0; i < 3; i++) {
      final source = tester.getRect(inBlock(i, find.byType(SourceText)));
      expect(source.bottom, tester.getRect(blocks.at(i)).bottom);
      if (inBlock(i, find.text('Someone')).evaluate().isEmpty) continue;
      final author = tester.getRect(inBlock(i, find.text('Someone')));
      expect(source.top - author.bottom, closeTo(lineGap, 0.5));
    }
  });

  testWidgets('all rows of Downloads have the same height', (tester) async {
    LibraryItem item(String id, String title, String? uploader) => LibraryItem(
      id: id,
      title: title,
      uploader: uploader,
      kind: MediaKind.video,
      addedAt: DateTime(2026),
    );
    final items = [
      item('1', 'Short', null),
      item('2', _long, _long),
      item('3', '流れ 🎬', 'Someone'),
    ];
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            for (final (i, entry) in items.indexed)
              VideoRow(item: entry, onSelect: () {}, missing: i == 1),
          ],
        ),
      ),
    );
    final heights = {
      for (final element in find.byType(VideoRow).evaluate())
        (element.renderObject! as RenderBox).size.height,
    };
    expect(heights, hasLength(1), reason: '$heights');
  });
}

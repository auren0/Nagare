import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/features/library/ui/video_row.dart';
import 'package:nagare/l10n/app_localizations.dart';

final _item = LibraryItem(
  id: '1',
  title: 'Title',
  kind: MediaKind.video,
  addedAt: DateTime(2026),
);

Widget _row(bool? selected, {bool still = false}) => ProviderScope(
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Scaffold(
        body: VideoRow(item: _item, selected: selected, onSelect: () {}),
      ),
    ),
  ),
);

void main() {
  final box = find.byIcon(FluentIcons.checkbox_unchecked_24_regular);
  final title = find.text('Title');

  testWidgets('the row shifts smoothly into selection and back', (
    tester,
  ) async {
    await tester.pumpWidget(_row(null));
    final start = tester.getTopLeft(title).dx;
    await tester.pumpWidget(_row(false));
    await tester.pump(const Duration(milliseconds: 100));
    final midway = tester.getTopLeft(title).dx;
    await tester.pumpAndSettle();
    final end = tester.getTopLeft(title).dx;
    expect(midway, greaterThan(start));
    expect(midway, lessThan(end));
    await tester.pumpWidget(_row(null));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dx, start);
    expect(box, findsNothing);
  });

  testWidgets('no animation if the system removes them', (tester) async {
    await tester.pumpWidget(_row(null, still: true));
    final start = tester.getTopLeft(title).dx;
    await tester.pumpWidget(_row(false, still: true));
    await tester.pump();
    expect(tester.getTopLeft(title).dx, start + 36);
  });
}

import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/theme.dart';
import 'package:nagare/core/models/download.dart';
import 'package:nagare/features/player/ui/player_controls.dart';
import 'package:nagare/features/queue/ui/task_preview.dart';
import 'package:nagare/l10n/app_localizations.dart';

import 'fake_player.dart';

void main() {
  final themes = {
    'light': buildTheme(Brightness.light),
    'dark': buildTheme(Brightness.dark),
    'oled': buildTheme(Brightness.dark, const {}, true),
    'dynamic': buildTheme(Brightness.dark, const {'seed': 0xFF0078D7}),
  };
  const task = DownloadTask(
    request: DownloadRequest(id: '1', url: 'u', title: 't'),
    status: TaskStatus.done,
  );
  final widgets = <String, Widget>{
    'card': const SizedBox(width: 320, child: TaskPreview(task: task)),
    'player': PlayerControls(player: FakeMediaPlayer()),
  };

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final MapEntry(key: place, value: child) in widgets.entries) {
      testWidgets('the filled button icon is on primary: $place, $name', (
        tester,
      ) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: theme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                // An icon theme that is not the default one, as after a theme
                // change: this is what turned the icon white.
                body: IconTheme(
                  data: IconThemeData(color: Color(0xFFFFFFFF.toInt())),
                  child: child,
                ),
              ),
            ),
          ),
        );
        final icon = find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is IconButton && w.tooltip == 'Play',
          ),
          matching: find.byType(Icon),
        );
        Color? color() => IconTheme.of(tester.element(icon)).color;

        expect(color(), theme.colorScheme.onPrimary);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(icon));
        await tester.pumpAndSettle();
        expect(color(), theme.colorScheme.onPrimary);

        await mouse.down(tester.getCenter(icon));
        await tester.pumpAndSettle();
        expect(color(), theme.colorScheme.onPrimary);
        await mouse.cancel();
      });
    }
  }
}

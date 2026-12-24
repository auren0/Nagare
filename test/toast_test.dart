import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/widgets/toast.dart';
import 'package:nagare/l10n/app_localizations.dart';

void main() {
  testWidgets('a new toast replaces the old one and can be closed', (
    tester,
  ) async {
    late ScaffoldMessengerState messenger;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              messenger = ScaffoldMessenger.of(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      showToast(messenger, 'message $i');
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('message 4'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FluentIcons.dismiss_20_regular));
    await tester.pumpAndSettle();
    // Nothing was waiting behind it.
    expect(find.byType(SnackBar), findsNothing);
  });
}

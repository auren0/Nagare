import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/widgets/optional_scrollbar.dart';
import 'package:nagare/app/widgets/source_logo.dart';
import 'package:nagare/data/settings_store.dart';
import 'package:nagare/features/player/ui/seek_bar.dart';
import 'package:nagare/features/player/ui/subtitle_overlay.dart';
import 'package:nagare/features/settings/providers.dart';

void main() {
  testWidgets('the source line keeps its logo on the edge of the text', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: const Scaffold(
              body: Padding(
                padding: EdgeInsets.only(left: 20),
                child: SourceText('Pinterest', 'Pinterest · 736p MKV'),
              ),
            ),
          ),
        ),
      );
      final logo = tester.getRect(find.byType(SourceLogo));
      final text = tester.getRect(find.text('Pinterest · 736p MKV'));
      expect(logo.left, 20);
      expect(text.left - logo.right, 8);
      expect(logo.center.dy, lessThan(text.bottom));
    }
  });

  testWidgets('a tap on the bar jumps at once, a drag scrubs first', (
    tester,
  ) async {
    final scrubbed = <Duration>[];
    final sought = <Duration>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SeekBar(
            position: Duration.zero,
            duration: const Duration(seconds: 100),
            onScrub: scrubbed.add,
            onSeek: sought.add,
          ),
        ),
      ),
    );
    final slider = tester.getRect(find.byType(Slider));
    final gesture = await tester.startGesture(slider.center);
    await tester.pump(const Duration(milliseconds: 150));
    // Already on the way before the finger is lifted.
    expect(scrubbed, hasLength(1));
    expect(sought, isEmpty);
    await gesture.up();
    await tester.pump();
    expect(sought.single, scrubbed.single);
  });

  test('subtitles are readable upright and grow with the picture', () {
    expect(subtitleFontSize(const Size(392, 430)), 14);
    expect(subtitleFontSize(const Size(1920, 1080)), 40);
    // Picture-in-picture is too small for the floor.
    expect(subtitleFontSize(const Size(250, 108)), lessThan(12));
  });

  testWidgets('the desktop scroll bar follows the setting', (tester) async {
    final container = ProviderContainer(
      overrides: [settingsStoreProvider.overrideWithValue(SettingsStore())],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: OptionalScrollbar(
              builder: (controller) => ListView(
                controller: controller,
                children: const [SizedBox(height: 3000)],
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> scroll() async {
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      // The first frame starts the fade, the second one finishes it.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    // One bar only, not a second one added by the desktop.
    expect(find.byType(RawScrollbar), findsNothing);
    await scroll();
    expect(find.byType(Scrollbar), paints..rrect());

    container.read(scrollbarProvider.notifier).set(false);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await scroll();
    expect(find.byType(Scrollbar), isNot(paints..rrect()));
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  test('the new settings are kept', () {
    final store = SettingsStore();
    final first = ProviderContainer(
      overrides: [settingsStoreProvider.overrideWithValue(store)],
    );
    expect(first.read(scrollbarProvider), isTrue);
    expect(first.read(subtitleSizeProvider), SubtitleSize.medium);
    first.read(scrollbarProvider.notifier).set(false);
    first.read(subtitleSizeProvider.notifier).set(SubtitleSize.large);
    first.dispose();
    final second = ProviderContainer(
      overrides: [settingsStoreProvider.overrideWithValue(store)],
    );
    expect(second.read(scrollbarProvider), isFalse);
    expect(second.read(subtitleSizeProvider), SubtitleSize.large);
    second.dispose();
  });
}

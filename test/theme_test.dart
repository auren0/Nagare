import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nagare/app/theme.dart';
import 'package:nagare/data/database.dart';
import 'package:nagare/data/settings_store.dart';
import 'package:nagare/features/settings/providers.dart';

void main() {
  test('the chosen theme survives a restart', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    Future<ProviderContainer> start() async {
      final container = ProviderContainer(
        overrides: [
          settingsStoreProvider.overrideWithValue(
            await SettingsStore.open(database),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    final first = await start();
    expect(first.read(themeModeProvider), AppThemeMode.system);
    first.read(themeModeProvider.notifier).set(AppThemeMode.oled);
    await pumpEventQueue();

    final second = await start();
    expect(second.read(themeModeProvider), AppThemeMode.oled);
    expect(second.read(themeModeProvider).material, ThemeMode.dark);
  });

  test('OLED is pure black, with and without system colors', () {
    for (final system in <Map<String, int>>[
      {},
      {'seed': 0xFF3366CC, 'surface': 0xFF101418},
    ]) {
      final scheme = buildTheme(Brightness.dark, system, true).colorScheme;
      expect(scheme.surface, const Color(0xFF000000));
      // Cards must still be seen on it.
      expect(scheme.surfaceContainer, isNot(const Color(0xFF000000)));
    }
  });
}

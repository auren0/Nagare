import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'choice_tile.dart';

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  // Language names are written in their own language, so they are not l10n.
  static const _languages = {'ru': 'Русский', 'en': 'English', 'de': 'Deutsch'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    return LargeTitlePage(
      title: l10n.appearance,
      slivers: [
        SliverList.list(
          children: [
            TileGroup(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  secondary: const TileIcon(FluentIcons.color_24_regular),
                  title: Text(l10n.dynamicColor),
                  subtitle: Text(l10n.dynamicColorDesc),
                  value: ref.watch(dynamicColorProvider),
                  onChanged: ref.read(dynamicColorProvider.notifier).set,
                ),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  secondary: const TileIcon(
                    FluentIcons.arrow_bidirectional_up_down_24_regular,
                  ),
                  title: Text(l10n.showScrollbar),
                  value: ref.watch(scrollbarProvider),
                  onChanged: ref.read(scrollbarProvider.notifier).set,
                ),
              ],
            ),
            TileGroup(
              label: l10n.theme,
              children: [
                for (final (value, icon, text) in [
                  (
                    AppThemeMode.system,
                    FluentIcons.laptop_24_regular,
                    l10n.themeSystem,
                  ),
                  (
                    AppThemeMode.light,
                    FluentIcons.weather_sunny_24_regular,
                    l10n.themeLight,
                  ),
                  (
                    AppThemeMode.dark,
                    FluentIcons.weather_moon_24_regular,
                    l10n.themeDark,
                  ),
                  (
                    AppThemeMode.oled,
                    FluentIcons.dark_theme_24_regular,
                    l10n.themeOled,
                  ),
                ])
                  ChoiceTile(
                    icon: icon,
                    label: text,
                    selected: mode == value,
                    onTap: () =>
                        ref.read(themeModeProvider.notifier).set(value),
                  ),
              ],
            ),
            TileGroup(
              label: l10n.language,
              children: [
                ChoiceTile(
                  icon: FluentIcons.globe_24_regular,
                  label: l10n.languageSystem,
                  selected: locale == null,
                  onTap: () => ref.read(localeProvider.notifier).set(null),
                ),
                for (final entry in _languages.entries)
                  ChoiceTile(
                    icon: FluentIcons.local_language_24_regular,
                    label: entry.value,
                    selected: locale?.languageCode == entry.key,
                    onTap: () => ref
                        .read(localeProvider.notifier)
                        .set(Locale(entry.key)),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/section_label.dart';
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
    Widget label(String text) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SectionLabel(text),
    );
    return LargeTitlePage(
      title: l10n.appearance,
      slivers: [
        SliverList.list(
          children: [
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(l10n.dynamicColor),
              subtitle: Text(l10n.dynamicColorDesc),
              value: ref.watch(dynamicColorProvider),
              onChanged: ref.read(dynamicColorProvider.notifier).set,
            ),
            label(l10n.theme),
            for (final (value, text) in [
              (ThemeMode.system, l10n.themeSystem),
              (ThemeMode.light, l10n.themeLight),
              (ThemeMode.dark, l10n.themeDark),
            ])
              ChoiceTile(
                label: text,
                selected: mode == value,
                onTap: () => ref.read(themeModeProvider.notifier).set(value),
              ),
            label(l10n.language),
            ChoiceTile(
              label: l10n.languageSystem,
              selected: locale == null,
              onTap: () => ref.read(localeProvider.notifier).set(null),
            ),
            for (final entry in _languages.entries)
              ChoiceTile(
                label: entry.value,
                selected: locale?.languageCode == entry.key,
                onTap: () =>
                    ref.read(localeProvider.notifier).set(Locale(entry.key)),
              ),
          ],
        ),
      ],
    );
  }
}

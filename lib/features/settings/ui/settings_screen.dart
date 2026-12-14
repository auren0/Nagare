import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  // Language names are written in their own language, so they are not l10n.
  static const _languages = {'ru': 'Русский', 'en': 'English', 'de': 'Deutsch'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.theme),
            trailing: DropdownButton<ThemeMode>(
              icon: const Icon(FluentIcons.chevron_down_24_regular),
              value: mode,
              items: [
                for (final (value, label) in [
                  (ThemeMode.system, l10n.themeSystem),
                  (ThemeMode.light, l10n.themeLight),
                  (ThemeMode.dark, l10n.themeDark),
                ])
                  DropdownMenuItem(value: value, child: Text(label)),
              ],
              onChanged: (v) => ref.read(themeModeProvider.notifier).set(v!),
            ),
          ),
          ListTile(
            title: Text(l10n.language),
            trailing: DropdownButton<String>(
              icon: const Icon(FluentIcons.chevron_down_24_regular),
              value: locale?.languageCode ?? '',
              items: [
                DropdownMenuItem(value: '', child: Text(l10n.languageSystem)),
                for (final entry in _languages.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (code) => ref
                  .read(localeProvider.notifier)
                  .set(code == null || code.isEmpty ? null : Locale(code)),
            ),
          ),
          ListTile(
            title: Text(l10n.engineVersion),
            trailing: Text(ref.watch(engineVersionProvider).value ?? '…'),
          ),
          if (kDebugMode)
            ListTile(
              title: Text(l10n.debug),
              trailing: const Icon(FluentIcons.chevron_right_24_regular),
              onTap: () => context.push('/debug'),
            ),
        ],
      ),
    );
  }
}

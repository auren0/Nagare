import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../l10n/app_localizations.dart';
import 'setting_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LargeTitlePage(
      title: l10n.settings,
      bigTitle: true,
      slivers: [
        SliverList.list(
          children: [
            for (final (page, icon, title, description) in [
              (
                'general',
                FluentIcons.settings_24_filled,
                l10n.general,
                l10n.generalDesc,
              ),
              (
                'format',
                FluentIcons.video_24_filled,
                l10n.format,
                l10n.formatDesc,
              ),
              (
                'network',
                FluentIcons.wifi_1_24_filled,
                l10n.network,
                l10n.networkDesc,
              ),
              (
                'appearance',
                FluentIcons.color_24_filled,
                l10n.appearance,
                l10n.appearanceDesc,
              ),
              ('about', FluentIcons.info_24_filled, l10n.about, l10n.aboutDesc),
            ])
              SettingTile(
                icon: icon,
                title: title,
                description: description,
                onTap: () => context.push('/settings/$page'),
              ),
          ],
        ),
      ],
    );
  }
}

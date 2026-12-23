import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../l10n/app_localizations.dart';
import 'setting_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget page(String path, IconData icon, String title, String text) =>
        SettingTile.link(
          icon: icon,
          title: title,
          description: text,
          onTap: () => context.push('/settings/$path'),
        );
    return LargeTitlePage(
      title: l10n.settings,
      bigTitle: true,
      slivers: [
        SliverList.list(
          children: [
            TileGroup(
              label: l10n.downloads,
              children: [
                page(
                  'general',
                  FluentIcons.settings_24_regular,
                  l10n.general,
                  l10n.generalDesc,
                ),
                page(
                  'format',
                  FluentIcons.video_24_regular,
                  l10n.format,
                  l10n.formatDesc,
                ),
                page(
                  'network',
                  FluentIcons.wifi_1_24_regular,
                  l10n.network,
                  l10n.networkDesc,
                ),
              ],
            ),
            TileGroup(
              label: l10n.appSection,
              children: [
                page(
                  'appearance',
                  FluentIcons.color_24_regular,
                  l10n.appearance,
                  l10n.appearanceDesc,
                ),
                page(
                  'about',
                  FluentIcons.info_24_regular,
                  l10n.about,
                  l10n.aboutDesc,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

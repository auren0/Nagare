import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../l10n/app_localizations.dart';
import 'setting_tile.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LargeTitlePage(
      title: l10n.about,
      slivers: [
        SliverList.list(
          children: [
            TileGroup(
              children: [
                SettingTile(
                  icon: FluentIcons.info_24_regular,
                  title: 'Nagare',
                  description: l10n.license,
                ),
                SettingTile(
                  icon: FluentIcons.heart_24_regular,
                  title: l10n.sealCredit,
                ),
                SettingTile.link(
                  icon: FluentIcons.document_text_24_regular,
                  title: l10n.licenses,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Nagare',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

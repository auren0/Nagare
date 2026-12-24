import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/version.dart';
import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../engine/engine_provider.dart';
import '../../../l10n/app_localizations.dart';
import 'setting_tile.dart';

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  title: 'Nagare $appVersion',
                  description: l10n.license,
                ),
                SettingTile(
                  icon: FluentIcons.heart_24_regular,
                  title: l10n.sealCredit,
                ),
                SettingTile(
                  icon: FluentIcons.text_font_24_regular,
                  title: l10n.fontsCredit,
                  description: 'Manrope, Shippori Mincho (SIL OFL 1.1)',
                ),
                if (ref.watch(imageEngineProvider) != null)
                  SettingTile.link(
                    icon: FluentIcons.image_24_regular,
                    title: 'gallery-dl (GPL-2.0)',
                    description: l10n.galleryCredit,
                    onTap: () => launchUrl(
                      Uri.parse('https://codeberg.org/mikf/gallery-dl'),
                    ),
                  ),
                SettingTile.link(
                  icon: FluentIcons.document_text_24_regular,
                  title: l10n.licenses,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Nagare',
                    applicationVersion: appVersion,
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

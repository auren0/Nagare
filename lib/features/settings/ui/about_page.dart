import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../l10n/app_localizations.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const padding = EdgeInsets.symmetric(horizontal: 24);
    return LargeTitlePage(
      title: l10n.about,
      slivers: [
        SliverList.list(
          children: [
            ListTile(
              contentPadding: padding,
              title: const Text('Nagare'),
              subtitle: Text(l10n.license),
            ),
            ListTile(contentPadding: padding, title: Text(l10n.sealCredit)),
            ListTile(
              contentPadding: padding,
              title: Text(l10n.licenses),
              onTap: () =>
                  showLicensePage(context: context, applicationName: 'Nagare'),
            ),
          ],
        ),
      ],
    );
  }
}

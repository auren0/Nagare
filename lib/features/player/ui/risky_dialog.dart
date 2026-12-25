import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_dialog.dart';
import '../../../l10n/app_localizations.dart';

/// Nagare never runs a program it downloaded. True to show where it is.
Future<bool> askAboutRiskyFile(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final show = await showAppDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(
        FluentIcons.warning_24_regular,
        color: Theme.of(context).colorScheme.error,
      ),
      title: Text(l10n.riskyTitle),
      content: SizedBox(width: 360, child: Text(l10n.riskyOpen)),
      actions: [
        TextButton.icon(
          icon: const Icon(FluentIcons.dismiss_20_regular),
          label: Text(l10n.cancel),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        FilledButton.icon(
          icon: const Icon(FluentIcons.folder_open_20_regular),
          label: Text(l10n.showInFolder),
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return show ?? false;
}

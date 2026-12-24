import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Cancel and confirm buttons at the bottom of the download sheet.
class SheetActions extends StatelessWidget {
  const SheetActions({
    super.key,
    required this.confirmLabel,
    required this.onConfirm,
    this.confirmIcon = FluentIcons.arrow_download_20_regular,
  });

  final IconData confirmIcon;

  final String confirmLabel;

  /// Null while busy.
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: OverflowBar(
        alignment: MainAxisAlignment.end,
        overflowAlignment: OverflowBarAlignment.end,
        spacing: 12,
        overflowSpacing: 8,
        children: [
          OutlinedButton.icon(
            icon: const Icon(FluentIcons.dismiss_circle_20_regular),
            label: Text(l10n.cancel),
            onPressed: () => Navigator.of(context).pop(),
          ),
          FilledButton.icon(
            icon: Icon(confirmIcon),
            label: Text(confirmLabel),
            onPressed: onConfirm,
          ),
        ],
      ),
    );
  }
}

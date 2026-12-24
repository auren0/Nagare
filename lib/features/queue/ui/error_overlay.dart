import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_dialog.dart';
import '../../../app/widgets/error_details.dart';
import '../../../core/utils/error_kind.dart';
import '../../../l10n/app_localizations.dart';

/// Why a download stopped, over its picture so that the card does not grow.
class ErrorOverlay extends StatelessWidget {
  const ErrorOverlay(this.error, {super.key});

  final String error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.78),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                friendlyError(l10n, error),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            // Our own reason: there is no raw text worth reading.
            if (classifyError(error) != ErrorKind.timeLimit)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  iconColor: Colors.white,
                ),
                icon: const Icon(FluentIcons.info_20_regular),
                label: Text(l10n.errorDetails),
                onPressed: () => _show(context),
              ),
          ],
        ),
      ),
    );
  }

  void _show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showAppDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(FluentIcons.error_circle_24_regular),
        title: Text(l10n.errorDetails),
        content: SingleChildScrollView(child: SelectableText(error)),
        actions: [
          TextButton.icon(
            icon: const Icon(FluentIcons.dismiss_20_regular),
            label: Text(MaterialLocalizations.of(context).closeButtonLabel),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

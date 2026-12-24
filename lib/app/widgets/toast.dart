import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// A button of a toast; pressing it closes the toast.
class ToastAction {
  const ToastAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

/// The one way the app shows a snackbar: the new one takes the place of
/// whatever is there at once, so that they never queue up.
void showToast(
  ScaffoldMessengerState messenger,
  String text, {
  IconData icon = FluentIcons.info_24_regular,
  ToastAction? action,
}) {
  final context = messenger.context;
  final colors = Theme.of(context).colorScheme;
  final l10n = AppLocalizations.of(context);
  messenger
    ..clearSnackBars()
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 4, 0),
        content: Row(
          children: [
            Icon(icon, color: colors.onInverseSurface),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(text),
              ),
            ),
            if (action != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: colors.inversePrimary,
                ),
                icon: Icon(action.icon),
                label: Text(action.label),
                onPressed: () {
                  messenger.hideCurrentSnackBar();
                  action.onPressed();
                },
              ),
            // Its own button: the built-in one has a Material icon.
            IconButton(
              tooltip: l10n.closeMessage,
              color: colors.onInverseSurface,
              icon: const Icon(FluentIcons.dismiss_20_regular),
              onPressed: messenger.hideCurrentSnackBar,
            ),
          ],
        ),
      ),
    );
}

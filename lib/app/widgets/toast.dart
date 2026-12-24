import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The one way the app shows a snackbar: the new one takes the place of
/// whatever is there at once, so that they never queue up.
void showToast(
  ScaffoldMessengerState messenger,
  String text, {
  IconData icon = FluentIcons.info_24_regular,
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

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/error_kind.dart';
import '../../l10n/app_localizations.dart';

/// The sentence shown instead of the raw [error].
String friendlyError(AppLocalizations l10n, String error, [ErrorKind? kind]) =>
    switch (kind ?? classifyError(error)) {
      ErrorKind.timeLimit => l10n.errorTimeLimit,
      ErrorKind.noSpace => l10n.errorNoSpace,
      ErrorKind.unsupported => l10n.errorUnsupported,
      ErrorKind.probeTimeout => l10n.errorProbeTimeout,
      ErrorKind.badCookies => l10n.errorBadCookies,
      ErrorKind.noApp => l10n.errorNoApp,
      ErrorKind.fileGone => l10n.fileMissing,
      ErrorKind.drm => l10n.errorDrm,
      ErrorKind.ageRestricted => l10n.errorAge,
      ErrorKind.geoBlocked => l10n.errorGeo,
      ErrorKind.loginRequired => l10n.errorLogin,
      ErrorKind.tooManyRequests => l10n.errorTooMany,
      ErrorKind.forbidden => l10n.errorForbidden,
      ErrorKind.notStarted => l10n.errorNotStarted,
      ErrorKind.unavailable => l10n.errorUnavailable,
      ErrorKind.network => l10n.errorNetwork,
      ErrorKind.noPictures => l10n.errorNoPictures,
      ErrorKind.noMedia => l10n.errorNoMedia,
      ErrorKind.nothingFound => l10n.errorNothingFound,
      ErrorKind.unknown => l10n.errorUnknown,
    };

/// The friendly sentence, with the raw text behind "Details".
class ErrorDetails extends StatefulWidget {
  const ErrorDetails(this.error, {super.key, this.kind});

  final String error;

  /// Known by the caller; otherwise read from [error].
  final ErrorKind? kind;

  @override
  State<ErrorDetails> createState() => _ErrorDetailsState();
}

class _ErrorDetailsState extends State<ErrorDetails> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          friendlyError(l10n, widget.error, widget.kind),
          style: TextStyle(color: theme.colorScheme.error),
        ),
        // Our own reason: there is no raw text worth reading.
        if (classifyError(widget.error) != ErrorKind.timeLimit)
          TextButton.icon(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              visualDensity: VisualDensity.compact,
            ),
            icon: Icon(
              _open
                  ? FluentIcons.chevron_up_20_regular
                  : FluentIcons.chevron_down_20_regular,
            ),
            label: Text(l10n.errorDetails),
            onPressed: () => setState(() => _open = !_open),
          ),
        if (_open)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: SingleChildScrollView(
              child: SelectableText(
                widget.error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

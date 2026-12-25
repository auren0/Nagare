import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// The two floating buttons of the home screen: paste and download.
class HomeButtons extends StatelessWidget {
  const HomeButtons({
    super.key,
    required this.onPaste,
    required this.onDownload,
  });

  final VoidCallback onPaste;
  final VoidCallback onDownload;

  static const _button = 56.0;
  static const _spacing = 24.0;
  static const _lift = 16.0;
  static const _gap = 24.0;

  /// What a list under the buttons leaves free at its end, so that its last
  /// card scrolls above them: the margin the scaffold keeps under them, their
  /// own lift and height, and some air. The system's bar comes on top.
  static double clearance(BuildContext context) =>
      kFloatingActionButtonMargin +
      _lift +
      2 * _button +
      _spacing +
      _gap +
      MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: _lift),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'paste',
            tooltip: l10n.paste,
            onPressed: onPaste,
            child: const Icon(FluentIcons.clipboard_paste_24_regular),
          ),
          const SizedBox(height: _spacing),
          FloatingActionButton(
            heroTag: 'download',
            tooltip: l10n.download,
            onPressed: onDownload,
            child: const Icon(FluentIcons.arrow_download_24_regular),
          ),
        ],
      ),
    );
  }
}

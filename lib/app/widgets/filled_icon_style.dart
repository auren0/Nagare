import 'package:material_ui/material_ui.dart';

/// For every `IconButton.filled`: the icon is "on primary" in all states.
///
/// Without it an ambient [IconTheme] that is not identical to the default one
/// (a theme half way through a change is enough) repaints the icon white.
ButtonStyle filledIconStyle(BuildContext context) {
  final color = Theme.of(context).colorScheme.onPrimary;
  return IconButton.styleFrom(
    foregroundColor: color,
    disabledForegroundColor: color,
  ).copyWith(
    foregroundColor: WidgetStatePropertyAll(color),
    iconColor: WidgetStatePropertyAll(color),
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/providers.dart';
import 'system_colors.dart';
import 'theme.dart';

/// The theme of the app, with the system colors if they are switched on.
final appThemeProvider = Provider.family<ThemeData, Brightness>(
  (ref, brightness) => buildTheme(
    brightness,
    ref.watch(dynamicColorProvider)
        ? ref.watch(systemColorsProvider(brightness)).value ?? const {}
        : const {},
    brightness == Brightness.dark &&
        ref.watch(themeModeProvider) == AppThemeMode.oled,
  ),
);

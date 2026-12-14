import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF1F6F8B);

ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  fontFamily: 'Manrope',
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
  actionIconTheme: ActionIconThemeData(
    backButtonIconBuilder: (_) => const Icon(FluentIcons.arrow_left_24_regular),
    closeButtonIconBuilder: (_) => const Icon(FluentIcons.dismiss_24_regular),
  ),
);

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The default warm theme: coral accent, orange secondary, brown surfaces.
ColorScheme _warm(Brightness brightness) {
  ColorScheme from(int seed, [DynamicSchemeVariant? variant]) =>
      ColorScheme.fromSeed(
        seedColor: Color(seed),
        brightness: brightness,
        dynamicSchemeVariant: variant ?? DynamicSchemeVariant.tonalSpot,
      );
  final accent = from(0xFFB84A4C);
  final secondary = from(0xFFB0603C);
  var neutral = from(0xFF8A6100, DynamicSchemeVariant.fidelity);
  if (brightness == Brightness.dark) {
    // Deeper browns than any generated variant gives.
    neutral = neutral.copyWith(
      surface: const Color(0xFF1B1205),
      onSurface: const Color(0xFFF6DFC9),
      onSurfaceVariant: const Color(0xFFDFC09F),
      surfaceContainerLowest: const Color(0xFF150D03),
      surfaceContainerLow: const Color(0xFF251A0E),
      surfaceContainer: const Color(0xFF291E11),
      surfaceContainerHigh: const Color(0xFF34281B),
      surfaceContainerHighest: const Color(0xFF3F3325),
      outline: const Color(0xFFA48D70),
      outlineVariant: const Color(0xFF57442C),
    );
  }
  return accent.copyWith(
    secondary: secondary.primary,
    onSecondary: secondary.onPrimary,
    secondaryContainer: secondary.primaryContainer,
    onSecondaryContainer: secondary.onPrimaryContainer,
    surface: neutral.surface,
    onSurface: neutral.onSurface,
    onSurfaceVariant: neutral.onSurfaceVariant,
    surfaceContainerLowest: neutral.surfaceContainerLowest,
    surfaceContainerLow: neutral.surfaceContainerLow,
    surfaceContainer: neutral.surfaceContainer,
    surfaceContainerHigh: neutral.surfaceContainerHigh,
    surfaceContainerHighest: neutral.surfaceContainerHighest,
    outline: neutral.outline,
    outlineVariant: neutral.outlineVariant,
  );
}

/// Pure black backgrounds; containers keep a little of their own tint, so that
/// cards and sheets stay apart from the background.
ColorScheme _black(ColorScheme s) {
  const black = Color(0xFF000000);
  Color dim(Color color, double keep) => Color.lerp(black, color, keep)!;
  return s.copyWith(
    surface: black,
    surfaceDim: black,
    surfaceContainerLowest: black,
    surfaceContainerLow: dim(s.surfaceContainerLow, 0.55),
    surfaceContainer: dim(s.surfaceContainer, 0.65),
    surfaceContainerHigh: dim(s.surfaceContainerHigh, 0.7),
    surfaceContainerHighest: dim(s.surfaceContainerHighest, 0.8),
    surfaceBright: dim(s.surfaceBright, 0.8),
  );
}

/// [system] holds wallpaper colors by role name (see SystemColors.kt).
ThemeData buildTheme(
  Brightness brightness, [
  Map<String, int> system = const {},
  bool black = false,
]) {
  final seed = system['seed'] ?? system['primary'];
  Color? role(String name) => switch (system[name]) {
    final value? => Color(value),
    null => null,
  };
  final base = seed == null
      ? _warm(brightness)
      : ColorScheme.fromSeed(seedColor: Color(seed), brightness: brightness);
  var scheme = base.copyWith(
    primary: role('primary'),
    onPrimary: role('on_primary'),
    primaryContainer: role('primary_container'),
    onPrimaryContainer: role('on_primary_container'),
    secondary: role('secondary'),
    onSecondary: role('on_secondary'),
    secondaryContainer: role('secondary_container'),
    onSecondaryContainer: role('on_secondary_container'),
    tertiary: role('tertiary'),
    onTertiary: role('on_tertiary'),
    tertiaryContainer: role('tertiary_container'),
    onTertiaryContainer: role('on_tertiary_container'),
    surface: role('surface'),
    onSurface: role('on_surface'),
    onSurfaceVariant: role('on_surface_variant'),
    surfaceContainerLowest: role('surface_container_lowest'),
    surfaceContainerLow: role('surface_container_low'),
    surfaceContainer: role('surface_container'),
    surfaceContainerHigh: role('surface_container_high'),
    surfaceContainerHighest: role('surface_container_highest'),
    outline: role('outline'),
    outlineVariant: role('outline_variant'),
  );
  if (black) scheme = _black(scheme);
  // Sheets, dialogs and menus have no shadow to stand out with on black.
  final edge = black
      ? BorderSide(color: scheme.outlineVariant)
      : BorderSide.none;
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Manrope',
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    appBarTheme: black
        ? const AppBarTheme(
            backgroundColor: Colors.black,
            surfaceTintColor: Colors.transparent,
          )
        : null,
    bottomSheetTheme: black
        ? BottomSheetThemeData(
            shape: RoundedRectangleBorder(
              side: edge,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
          )
        : null,
    dialogTheme: black
        ? DialogThemeData(
            shape: RoundedRectangleBorder(
              side: edge,
              borderRadius: BorderRadius.circular(28),
            ),
          )
        : null,
    popupMenuTheme: black
        ? PopupMenuThemeData(
            shape: RoundedRectangleBorder(
              side: edge,
              borderRadius: BorderRadius.circular(12),
            ),
          )
        : null,
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) =>
          const Icon(FluentIcons.arrow_left_24_regular),
      closeButtonIconBuilder: (_) => const Icon(FluentIcons.dismiss_24_regular),
    ),
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/platform_actions.dart';

/// Wallpaper colors, empty where the platform has none.
final systemColorsProvider =
    FutureProvider.family<Map<String, int>, Brightness>((
      ref,
      brightness,
    ) async {
      final actions = ref.watch(platformActionsProvider);
      if (actions == null) return const {};
      return actions.systemColors(dark: brightness == Brightness.dark);
    });

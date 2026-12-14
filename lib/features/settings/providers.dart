import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/engine_provider.dart';
import '../../engine/platform_actions.dart';

// Not persisted yet (stage 3).

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class DynamicColorNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final dynamicColorProvider = NotifierProvider<DynamicColorNotifier, bool>(
  DynamicColorNotifier.new,
);

const qualityHeights = [1080, 720, 480];

/// Video height for automatic downloads; null means the best available.
class PreferredHeightNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? height) => state = height;
}

final preferredHeightProvider = NotifierProvider<PreferredHeightNotifier, int?>(
  PreferredHeightNotifier.new,
);

/// Null follows the system language.
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  void set(Locale? locale) => state = locale;
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

final hasCookiesProvider = FutureProvider<bool>(
  (ref) async =>
      await ref.watch(platformActionsProvider)?.hasCookies() ?? false,
);

final engineVersionProvider = FutureProvider<String>(
  (ref) => ref.watch(downloadEngineProvider).version(),
);

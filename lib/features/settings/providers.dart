import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/media.dart';
import '../../data/settings_store.dart';

import 'package:material_ui/material_ui.dart';

import '../../engine/engine_provider.dart';
import '../../engine/platform_actions.dart';

int? _height(String? value) => value == null ? null : int.tryParse(value);

/// "oled" is the dark theme on pure black.
enum AppThemeMode {
  system(ThemeMode.system),
  light(ThemeMode.light),
  dark(ThemeMode.dark),
  oled(ThemeMode.dark);

  const AppThemeMode(this.material);

  final ThemeMode material;
}

class ThemeModeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() =>
      AppThemeMode.values.asNameMap()[ref
          .watch(settingsStoreProvider)
          .read('themeMode')] ??
      AppThemeMode.system;

  void set(AppThemeMode mode) {
    ref.read(settingsStoreProvider).write('themeMode', mode.name);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, AppThemeMode>(
  ThemeModeNotifier.new,
);

class DynamicColorNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(settingsStoreProvider).read('dynamicColor') == 'true';

  void set(bool value) {
    ref.read(settingsStoreProvider).write('dynamicColor', '$value');
    state = value;
  }
}

final dynamicColorProvider = NotifierProvider<DynamicColorNotifier, bool>(
  DynamicColorNotifier.new,
);

const qualityHeights = [1080, 720, 480];

/// Video height for automatic downloads; null means the best available.
class PreferredHeightNotifier extends Notifier<int?> {
  @override
  int? build() => _height(ref.watch(settingsStoreProvider).read('height'));

  void set(int? height) {
    ref.read(settingsStoreProvider).write('height', height?.toString());
    state = height;
  }
}

final preferredHeightProvider = NotifierProvider<PreferredHeightNotifier, int?>(
  PreferredHeightNotifier.new,
);

/// Picture links through gallery-dl, off until the user turns it on.
class ImagesNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsStoreProvider).read('images') == 'true';

  /// Turning it on downloads the program first; if that fails it stays off.
  Future<void> set(bool value) async {
    if (value) await ref.read(imageEngineProvider)?.install();
    ref.read(settingsStoreProvider).write('images', '$value');
    state = value;
  }
}

final imagesProvider = NotifierProvider<ImagesNotifier, bool>(
  ImagesNotifier.new,
);

/// The scroll bar of the home screen and of Downloads.
class ScrollbarNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsStoreProvider).read('scrollbar') != 'false';

  void set(bool value) {
    ref.read(settingsStoreProvider).write('scrollbar', '$value');
    state = value;
  }
}

final scrollbarProvider = NotifierProvider<ScrollbarNotifier, bool>(
  ScrollbarNotifier.new,
);

enum SubtitleSize {
  small(0.8),
  medium(1),
  large(1.35);

  const SubtitleSize(this.factor);

  final double factor;
}

class SubtitleSizeNotifier extends Notifier<SubtitleSize> {
  @override
  SubtitleSize build() =>
      SubtitleSize.values.asNameMap()[ref
          .watch(settingsStoreProvider)
          .read('subtitleSize')] ??
      SubtitleSize.medium;

  void set(SubtitleSize size) {
    ref.read(settingsStoreProvider).write('subtitleSize', size.name);
    state = size;
  }
}

final subtitleSizeProvider =
    NotifierProvider<SubtitleSizeNotifier, SubtitleSize>(
      SubtitleSizeNotifier.new,
    );

/// The kinds of files that open in another app instead of the built-in player.
class ExternalPlayerNotifier extends Notifier<Set<MediaKind>> {
  @override
  Set<MediaKind> build() {
    final store = ref.watch(settingsStoreProvider);
    return {
      for (final kind in MediaKind.values)
        if (store.read('external.${kind.name}') == 'true') kind,
    };
  }

  void set(MediaKind kind, {required bool external}) {
    ref.read(settingsStoreProvider).write('external.${kind.name}', '$external');
    state = external ? {...state, kind} : state.difference({kind});
  }
}

final externalPlayerProvider =
    NotifierProvider<ExternalPlayerNotifier, Set<MediaKind>>(
      ExternalPlayerNotifier.new,
    );

/// Null follows the system language.
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.watch(settingsStoreProvider).read('locale');
    return code == null ? null : Locale(code);
  }

  void set(Locale? locale) {
    ref.read(settingsStoreProvider).write('locale', locale?.languageCode);
    state = locale;
  }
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'system_colors.dart';
import 'theme.dart';

class NagareApp extends ConsumerStatefulWidget {
  const NagareApp({super.key});

  @override
  ConsumerState<NagareApp> createState() => _NagareAppState();
}

class _NagareAppState extends ConsumerState<NagareApp> {
  /// The wallpaper or accent color may have changed while we were away.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.invalidate(systemColorsProvider),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColor = ref.watch(dynamicColorProvider);
    ThemeData theme(Brightness brightness) => buildTheme(
      brightness,
      dynamicColor
          ? ref.watch(systemColorsProvider(brightness)).value ?? const {}
          : const {},
    );
    return MaterialApp.router(
      title: 'Nagare',
      routerConfig: ref.watch(routerProvider),
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}

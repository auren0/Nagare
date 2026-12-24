import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/player/ui/pip_view.dart';
import '../features/settings/providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'system_colors.dart';
import 'theme_provider.dart';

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
    return MaterialApp.router(
      title: 'Nagare',
      routerConfig: ref.watch(routerProvider),
      builder: (_, child) => PipView(child: child!),
      theme: ref.watch(appThemeProvider(Brightness.light)),
      darkTheme: ref.watch(appThemeProvider(Brightness.dark)),
      themeMode: ref.watch(themeModeProvider).material,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}

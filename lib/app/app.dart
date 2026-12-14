import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'system_colors.dart';
import 'theme.dart';

class NagareApp extends ConsumerWidget {
  const NagareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/home/ui/home_screen.dart';
import '../features/library/ui/downloads_screen.dart';
import '../features/player/ui/player_screen.dart';
import '../features/settings/ui/about_page.dart';
import '../features/settings/ui/appearance_page.dart';
import '../features/settings/ui/format_page.dart';
import '../features/settings/ui/general_page.dart';
import '../features/settings/ui/network_page.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/viewer/ui/image_screen.dart';
import 'shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      // The player covers the whole window, so it is not in the shell.
      GoRoute(
        path: '/player/:id',
        builder: (_, state) =>
            PlayerScreen(itemId: state.pathParameters['id']!),
      ),
      ShellRoute(
        builder: (_, _, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const HomeScreen(),
            routes: [
              GoRoute(
                path: 'downloads',
                builder: (_, _) => const DownloadsScreen(),
              ),
              GoRoute(
                path: 'settings',
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  for (final (path, page) in const [
                    ('general', GeneralPage()),
                    ('format', FormatPage()),
                    ('network', NetworkPage()),
                    ('appearance', AppearancePage()),
                    ('about', AboutPage()),
                  ])
                    GoRoute(path: path, builder: (_, _) => page),
                ],
              ),
              GoRoute(
                path: 'image/:id',
                builder: (_, state) =>
                    ImageScreen(itemId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

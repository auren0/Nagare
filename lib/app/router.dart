import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/debug/ui/debug_screen.dart';
import '../features/library/ui/library_screen.dart';
import '../features/player/ui/player_screen.dart';
import '../features/queue/ui/queue_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import 'shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          for (final (path, screen) in const [
            ('/', LibraryScreen()),
            ('/queue', QueueScreen()),
            ('/settings', SettingsScreen()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => screen)],
            ),
        ],
      ),
      GoRoute(path: '/debug', builder: (_, _) => const DebugScreen()),
      GoRoute(
        path: '/player/:id',
        builder: (_, state) =>
            PlayerScreen(itemId: state.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

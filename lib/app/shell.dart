import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/player/playback_session.dart';
import '../features/player/providers.dart';
import '../features/player/ui/mini_player.dart';
import '../features/player/ui/player_shortcuts.dart';
import 'widgets/large_title_page.dart';

/// Every screen but the player, with the mini-player under it while a file is
/// open.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(playbackSessionProvider);
    final player = item == null ? null : ref.watch(mediaPlayerProvider);
    // Over the keyboard the bar would only take room from what is typed.
    final show = item != null && MediaQuery.viewInsetsOf(context).bottom == 0;
    final page = Column(
      children: [
        Expanded(
          // The bar takes over the space of the system's bottom bar.
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: show,
            child: child,
          ),
        ),
        if (show)
          SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: MiniPlayer(item: item),
              ),
            ),
          ),
      ],
    );
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: CallbackShortcuts(
        bindings: {
          if (player != null)
            for (final MapEntry(:key, :value) in mediaKeys(player).entries)
              SingleActivator(key): value,
        },
        child: page,
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/models/library_item.dart';
import '../features/player/playback_session.dart';
import '../features/player/providers.dart';
import '../features/player/ui/mini_player.dart';
import '../features/player/ui/player_shortcuts.dart';
import 'motion.dart';
import 'widgets/large_title_page.dart';

/// Every screen but the player, with the mini-player under it while a file is
/// open.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with SingleTickerProviderStateMixin {
  late final _bar = AnimationController(vsync: this);

  /// What the bar shows; kept while it slides away.
  LibraryItem? _item;

  @override
  void initState() {
    super.initState();
    _bar.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() => _item = null);
      }
    });
  }

  @override
  void dispose() {
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = ref.watch(playbackSessionProvider);
    final player = item == null ? null : ref.watch(mediaPlayerProvider);
    // Over the keyboard the bar would only take room from what is typed.
    final show = item != null && MediaQuery.viewInsetsOf(context).bottom == 0;
    if (item != null) _item = item;
    _bar.duration = motion(context);
    if (show) {
      _bar.forward();
    } else if (!_bar.isDismissed) {
      _bar.reverse();
    }
    final eased = CurvedAnimation(parent: _bar, curve: Curves.easeInOutCubic);
    final media = MediaQuery.of(context);
    final page = Column(
      children: [
        Expanded(
          // The bar takes over the space of the system's bottom bar, bit by
          // bit, so that nothing above it jumps.
          child: AnimatedBuilder(
            animation: eased,
            child: widget.child,
            builder: (context, child) => MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  bottom: media.padding.bottom * (1 - eased.value),
                ),
                // The floating buttons are placed by this one.
                viewPadding: media.viewPadding.copyWith(
                  bottom: media.viewPadding.bottom * (1 - eased.value),
                ),
              ),
              child: child!,
            ),
          ),
        ),
        if (_item case final shown?)
          SizeTransition(
            sizeFactor: eased,
            // Its top stays with the growing space: it comes from below.
            alignment: Alignment.topCenter,
            child: FadeTransition(
              opacity: eased,
              child: SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: maxContentWidth,
                    ),
                    child: MiniPlayer(item: shown),
                  ),
                ),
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

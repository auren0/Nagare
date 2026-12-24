import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/theme_provider.dart';
import '../media_player.dart';
import 'player_controls.dart';
import 'video_gestures.dart';

/// A video with its bars, or over the whole window with controls that come on
/// tap or mouse move and leave while it plays. One layout for both, so that the
/// picture grows from one into the other.
class PlayerStage extends ConsumerStatefulWidget {
  const PlayerStage({
    super.key,
    required this.title,
    required this.appBar,
    required this.player,
    required this.video,
    required this.overlay,
    required this.fullscreen,
    required this.onFullscreen,
  });

  final String title;
  final PreferredSizeWidget appBar;
  final MediaPlayer player;
  final Widget video;

  /// The picture takes the window: fullscreen, or a phone on its side.
  final bool overlay;
  final bool fullscreen;
  final VoidCallback onFullscreen;

  @override
  ConsumerState<PlayerStage> createState() => _PlayerStageState();
}

class _PlayerStageState extends ConsumerState<PlayerStage>
    with SingleTickerProviderStateMixin {
  bool _visible = true;
  Timer? _timer;

  /// 0 with the bars, 1 with the picture over everything.
  late final _grow = AnimationController(
    vsync: this,
    value: widget.overlay ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    if (widget.overlay) _show();
  }

  @override
  void didUpdateWidget(PlayerStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.overlay == oldWidget.overlay) return;
    _grow.duration = motion(context, 260);
    if (widget.overlay) {
      _grow.forward();
      _show();
    } else {
      _timer?.cancel();
      _visible = true;
      _grow.reverse();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _grow.dispose();
    super.dispose();
  }

  void _show() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 3), () {
      if (widget.player.playback.value.playing) {
        setState(() => _visible = false);
      } else {
        _show();
      }
    });
    if (!_visible) setState(() => _visible = true);
  }

  void _toggle() {
    if (!_visible) return _show();
    _timer?.cancel();
    setState(() => _visible = false);
  }

  Widget _bar(Alignment edge, Widget child) => Align(
    alignment: edge,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: edge,
          end: -edge,
          colors: [Colors.black.withValues(alpha: 0.75), Colors.transparent],
        ),
      ),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final top = kToolbarHeight + MediaQuery.paddingOf(context).top;
    final background = Theme.of(context).scaffoldBackgroundColor;
    // Built here, so that a frame of the transition does not rebuild them.
    final controls = SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          // Keys belong to the shortcuts, not to a focused button.
          ExcludeFocus(
            child: PlayerControls(
              player: widget.player,
              onFullscreen: widget.onFullscreen,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
    final video = VideoGestures(
      player: widget.player,
      onTap: widget.overlay ? _toggle : null,
      child: widget.video,
    );
    final over = Theme(
      data: ref.watch(appThemeProvider(Brightness.dark)),
      child: ExcludeFocus(child: _overlay()),
    );
    return AnimatedBuilder(
      animation: _grow,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(_grow.value);
        final bars = AlwaysStoppedAnimation(1 - t);
        // A bar folding away towards its edge of the window.
        Widget fold(Alignment edge, Widget child) => t == 1
            ? const SizedBox.shrink()
            : IgnorePointer(
                ignoring: widget.overlay,
                child: FadeTransition(
                  opacity: bars,
                  child: SizeTransition(
                    sizeFactor: bars,
                    alignment: edge,
                    child: child,
                  ),
                ),
              );
        return Scaffold(
          backgroundColor: Color.lerp(background, Colors.black, t),
          body: MouseRegion(
            cursor: widget.overlay && !_visible
                ? SystemMouseCursors.none
                : MouseCursor.defer,
            onHover: widget.overlay ? (_) => _show() : null,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  children: [
                    fold(
                      Alignment.bottomCenter,
                      SizedBox(height: top, child: widget.appBar),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12 * (1 - t)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20 * (1 - t)),
                          child: video,
                        ),
                      ),
                    ),
                    fold(Alignment.topCenter, controls),
                  ],
                ),
                // Kept in the tree when hidden, so that an open menu works.
                if (widget.overlay || t > 0)
                  IgnorePointer(
                    ignoring: !widget.overlay || !_visible,
                    child: Opacity(
                      opacity: t,
                      child: AnimatedOpacity(
                        opacity: _visible ? 1 : 0,
                        duration: motion(context, 200),
                        child: Listener(
                          onPointerDown: (_) => _show(),
                          child: over,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _overlay() => Material(
    type: MaterialType.transparency,
    child: Stack(
      children: [
        _bar(
          Alignment.topCenter,
          SafeArea(
            bottom: false,
            child: Row(
              children: [
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(FluentIcons.arrow_left_24_regular),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Builder(
                    builder: (context) => Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
        _bar(
          Alignment.bottomCenter,
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 8),
              child: PlayerControls(
                player: widget.player,
                fullscreen: widget.fullscreen,
                onFullscreen: widget.onFullscreen,
                onInteraction: _show,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

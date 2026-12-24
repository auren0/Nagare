import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme_provider.dart';
import '../media_player.dart';
import 'player_controls.dart';

/// The picture over the whole window; controls come on tap or mouse move and
/// leave while the video plays.
class FullscreenView extends ConsumerStatefulWidget {
  const FullscreenView({
    super.key,
    required this.title,
    required this.player,
    required this.video,
    required this.fullscreen,
    required this.onFullscreen,
  });

  final String title;
  final MediaPlayer player;
  final Widget video;
  final bool fullscreen;
  final VoidCallback onFullscreen;

  @override
  ConsumerState<FullscreenView> createState() => _FullscreenViewState();
}

class _FullscreenViewState extends ConsumerState<FullscreenView> {
  bool _visible = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void dispose() {
    _timer?.cancel();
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: MouseRegion(
      cursor: _visible ? MouseCursor.defer : SystemMouseCursors.none,
      onHover: (_) => _show(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            child: IgnorePointer(child: widget.video),
          ),
          // Kept in the tree when hidden, so that an open menu still works.
          IgnorePointer(
            ignoring: !_visible,
            child: AnimatedOpacity(
              opacity: _visible ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Listener(
                onPointerDown: (_) => _show(),
                child: Theme(
                  data: ref.watch(appThemeProvider(Brightness.dark)),
                  child: ExcludeFocus(child: _overlay()),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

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

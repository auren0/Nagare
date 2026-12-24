import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/screen_controls.dart';
import '../media_player.dart';
import 'player_controls.dart';

/// Drags starting this close to the top or bottom belong to the system.
const _edge = 40.0;

/// Gestures over the picture: a double tap on a side jumps, and on a phone a
/// vertical drag sets the brightness (left half) or the volume (right half).
class VideoGestures extends ConsumerStatefulWidget {
  const VideoGestures({
    super.key,
    required this.player,
    required this.child,
    this.onTap,
  });

  final MediaPlayer player;
  final Widget child;
  final VoidCallback? onTap;

  @override
  ConsumerState<VideoGestures> createState() => _VideoGesturesState();
}

class _VideoGesturesState extends ConsumerState<VideoGestures> {
  Offset _tap = Offset.zero;

  /// What the last gesture did, shown for a moment.
  (IconData, String)? _hint;
  Timer? _timer;

  /// The level being dragged, null when no drag is on.
  double? _level;
  bool _volume = false;
  bool _dragging = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _show(IconData icon, String text) {
    _timer?.cancel();
    setState(() => _hint = (icon, text));
    _timer = Timer(const Duration(milliseconds: 700), () {
      setState(() => _hint = null);
    });
  }

  void _doubleTap() {
    final back = _tap.dx < context.size!.width / 2;
    skip(widget.player, back ? -skipStep : skipStep);
    _show(
      back
          ? FluentIcons.skip_back_10_24_regular
          : FluentIcons.skip_forward_10_24_regular,
      '${back ? '−' : '+'}${skipStep.inSeconds}',
    );
  }

  Future<void> _dragStart(ScreenControls screen, DragStartDetails d) async {
    final size = context.size!;
    final y = d.localPosition.dy;
    if (y < _edge || y > size.height - _edge) return;
    _dragging = true;
    _volume = d.localPosition.dx >= size.width / 2;
    final level = await (_volume ? screen.volume() : screen.brightness());
    if (mounted && _dragging) _level = level;
  }

  void _dragUpdate(ScreenControls screen, DragUpdateDetails d) {
    final level = _level;
    if (level == null) return;
    // The whole height of the picture, but never less than a thumb's sweep.
    final height = context.size!.height.clamp(240.0, double.infinity);
    final next = _level = (level - d.delta.dy / height).clamp(0.0, 1.0);
    unawaited(
      _volume ? screen.setVolume(next) : screen.setBrightness(next),
    );
    _show(
      _volume
          ? (next == 0
                ? FluentIcons.speaker_mute_24_regular
                : FluentIcons.speaker_2_24_regular)
          : FluentIcons.brightness_high_24_regular,
      '${(next * 100).round()}%',
    );
  }

  void _dragEnd() {
    _dragging = false;
    _level = null;
  }

  @override
  Widget build(BuildContext context) {
    final screen = ref.watch(screenControlsProvider);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onDoubleTapDown: (d) => _tap = d.localPosition,
      onDoubleTap: _doubleTap,
      onVerticalDragStart: screen == null
          ? null
          : (d) => _dragStart(screen, d),
      onVerticalDragUpdate: screen == null
          ? null
          : (d) => _dragUpdate(screen, d),
      onVerticalDragEnd: screen == null ? null : (_) => _dragEnd(),
      onVerticalDragCancel: screen == null ? null : _dragEnd,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: widget.child),
          if (_hint case final hint?)
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(hint.$1, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        hint.$2,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

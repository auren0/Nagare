import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../l10n/app_localizations.dart';
import '../media_player.dart';
import 'player_controls.dart';

const _height = 280.0;

/// What is below the popup: the seek bar and the buttons.
const _below = 130.0;

/// Room past both ends of the track, so that the thumb is whole and can be
/// taken from any side at 0 and at 100.
const _end = 24.0;

/// A vertical [Slider] for the looks; the pointers are handled here. With a
/// padding the slider itself only feels its track, half a thumb short.
class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({
    required this.value,
    required this.onChanged,
    required this.current,
    required this.onDrag,
  });

  /// Several wheel steps can come before the next frame.
  final double Function() current;

  final double value;
  final ValueChanged<double> onChanged;

  /// True while the thumb is held: it follows without easing then.
  final ValueChanged<bool> onDrag;

  void _set(double value) => onChanged(value.clamp(0, 100));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      void at(Offset position) =>
          _set(100 * (1 - (position.dy - _end) / (box.maxHeight - 2 * _end)));
      return Listener(
        onPointerSignal: (event) {
          if (event is! PointerScrollEvent) return;
          GestureBinding.instance.pointerSignalResolver.register(
            event,
            (_) => _set(current() - 5 * event.scrollDelta.dy.sign),
          );
        },
        child: Semantics(
          slider: true,
          value: '${value.round()}',
          increasedValue: '${(value + 5).clamp(0, 100).round()}',
          decreasedValue: '${(value - 5).clamp(0, 100).round()}',
          onIncrease: () => _set(value + 5),
          onDecrease: () => _set(value - 5),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => at(details.localPosition),
            onVerticalDragStart: (details) {
              onDrag(true);
              at(details.localPosition);
            },
            onVerticalDragUpdate: (details) => at(details.localPosition),
            onVerticalDragEnd: (_) => onDrag(false),
            onVerticalDragCancel: () => onDrag(false),
            child: IgnorePointer(
              child: RotatedBox(
                quarterTurns: 3,
                // The keyboard still works on it.
                child: Slider(
                  max: 100,
                  padding: const EdgeInsets.symmetric(horizontal: _end),
                  value: value,
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

IconData _volumeIcon(double volume) => switch (volume) {
  0 => FluentIcons.speaker_mute_24_regular,
  < 50 => FluentIcons.speaker_1_24_regular,
  _ => FluentIcons.speaker_2_24_regular,
};

/// The speaker of the current level, fading into the next one.
Widget _speaker(BuildContext context, double volume) {
  final icon = _volumeIcon(volume);
  return AnimatedSwitcher(
    duration: motion(context, 160),
    transitionBuilder: (child, animation) => ScaleTransition(
      scale: Tween(begin: 0.8, end: 1.0).animate(animation),
      child: FadeTransition(opacity: animation, child: child),
    ),
    child: Icon(icon, key: ValueKey(icon)),
  );
}

/// The level and, under the slider, the mute toggle.
class _Popup extends StatefulWidget {
  const _Popup({required this.player});

  final MediaPlayer player;

  @override
  State<_Popup> createState() => _PopupState();
}

class _PopupState extends State<_Popup> {
  var _dragging = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final player = widget.player;
    return ValueListenableBuilder(
      valueListenable: player.playback,
      builder: (context, playback, _) {
        final muted = playback.volume == 0;
        return SizedBox(
          width: 56,
          // A phone on its side has less room over the seek bar.
          height: min(_height, MediaQuery.sizeOf(context).height - _below),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Expanded(
                child: TweenAnimationBuilder(
                  tween: Tween<double>(end: playback.volume.clamp(0, 100)),
                  duration: _dragging ? Duration.zero : motion(context, 160),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => Column(
                    children: [
                      Text(
                        '${value.round()}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Expanded(
                        child: _VolumeSlider(
                          value: value,
                          onChanged: player.setVolume,
                          current: () => player.playback.value.volume,
                          onDrag: (dragging) =>
                              setState(() => _dragging = dragging),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: muted ? l10n.unmute : l10n.mute,
                isSelected: muted,
                style: IconButton.styleFrom(
                  backgroundColor: muted
                      ? colors.errorContainer
                      : colors.secondaryContainer,
                  foregroundColor: muted
                      ? colors.onErrorContainer
                      : colors.onSecondaryContainer,
                ),
                icon: _speaker(context, playback.volume),
                onPressed: () => toggleMute(player),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

/// A speaker icon; the slider comes in a popup above it, so it takes no room
/// in the row.
class VolumeButton extends StatefulWidget {
  const VolumeButton({super.key, required this.player, this.onInteraction});

  final MediaPlayer player;

  /// The popup is in an overlay; this tells the player it is being used.
  final VoidCallback? onInteraction;

  @override
  State<VolumeButton> createState() => _VolumeButtonState();
}

class _VolumeButtonState extends State<VolumeButton>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  late final _animation = AnimationController(vsync: this);
  late final _curve = CurvedAnimation(
    parent: _animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  var _open = false;

  @override
  void dispose() {
    _curve.dispose();
    _animation.dispose();
    super.dispose();
  }

  Future<void> _set(bool open) async {
    if (open == _open) return;
    setState(() => _open = open);
    _animation.duration = motion(context, 180);
    if (open) {
      _portal.show();
      await _animation.forward();
    } else {
      await _animation.reverse();
      if (mounted && !_open) _portal.hide();
    }
  }

  Widget _overlay(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.topCenter,
        followerAnchor: Alignment.bottomCenter,
        // Clear of the seek bar, which runs right over the buttons.
        offset: const Offset(0, -48),
        child: TapRegion(
          groupId: this,
          child: IgnorePointer(
            ignoring: !_open,
            child: FadeTransition(
              opacity: _curve,
              child: AnimatedBuilder(
                animation: _curve,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, 8 * (1 - _curve.value)),
                  child: Transform.scale(
                    scale: 0.92 + 0.08 * _curve.value,
                    alignment: Alignment.bottomCenter,
                    child: child,
                  ),
                ),
                child: Material(
                  color: theme.colorScheme.surfaceContainerHigh,
                  elevation: 3,
                  borderRadius: BorderRadius.circular(28),
                  child: Listener(
                    onPointerDown: (_) => widget.onInteraction?.call(),
                    onPointerMove: (_) => widget.onInteraction?.call(),
                    child: _Popup(player: widget.player),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _overlay,
      child: TapRegion(
        groupId: this,
        onTapOutside: (_) => _set(false),
        child: CompositedTransformTarget(
          link: _link,
          child: ValueListenableBuilder(
            valueListenable: widget.player.playback,
            builder: (context, playback, _) => IconButton(
              tooltip: l10n.volume,
              icon: _speaker(context, playback.volume),
              onPressed: () => _set(!_open),
            ),
          ),
        ),
      ),
    );
  }
}

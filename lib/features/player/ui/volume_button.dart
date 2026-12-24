import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../media_player.dart';
import 'player_controls.dart';

const _height = 280.0;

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
  });

  /// Several wheel steps can come before the next frame.
  final double Function() current;

  final double value;
  final ValueChanged<double> onChanged;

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
            onVerticalDragStart: (details) => at(details.localPosition),
            onVerticalDragUpdate: (details) => at(details.localPosition),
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

/// A speaker icon; the slider comes in a popup above it, so it takes no room
/// in the row.
class VolumeButton extends StatelessWidget {
  const VolumeButton({super.key, required this.player, this.onInteraction});

  final MediaPlayer player;

  /// The popup is in an overlay; this tells the player it is being used.
  final VoidCallback? onInteraction;

  static IconData _icon(double volume) => switch (volume) {
    0 => FluentIcons.speaker_mute_24_regular,
    < 50 => FluentIcons.speaker_1_24_regular,
    _ => FluentIcons.speaker_2_24_regular,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      alignmentOffset: const Offset(-4, 8),
      style: const MenuStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(28)),
          ),
        ),
      ),
      menuChildren: [
        Listener(
          onPointerDown: (_) => onInteraction?.call(),
          onPointerMove: (_) => onInteraction?.call(),
          child: ValueListenableBuilder(
            valueListenable: player.playback,
            builder: (context, playback, _) => SizedBox(
              width: 48,
              height: _height,
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  Text(
                    '${playback.volume.round()}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  Expanded(
                    child: _VolumeSlider(
                      value: playback.volume.clamp(0, 100),
                      onChanged: player.setVolume,
                      current: () => player.playback.value.volume,
                    ),
                  ),
                  IconButton(
                    tooltip: playback.volume == 0 ? l10n.unmute : l10n.mute,
                    icon: Icon(_icon(playback.volume)),
                    onPressed: () => toggleMute(player),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      builder: (context, menu, _) => ValueListenableBuilder(
        valueListenable: player.playback,
        builder: (context, playback, _) => IconButton(
          tooltip: l10n.volume,
          icon: Icon(_icon(playback.volume)),
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        ),
      ),
    );
  }
}

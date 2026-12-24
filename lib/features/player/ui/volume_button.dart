import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../media_player.dart';
import 'player_controls.dart';

const _height = 232.0;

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
              height: _height - 16,
              child: Column(
                children: [
                  Text(
                    '${playback.volume.round()}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  Expanded(
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: Slider(
                        max: 100,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        value: playback.volume.clamp(0, 100),
                        onChanged: player.setVolume,
                      ),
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

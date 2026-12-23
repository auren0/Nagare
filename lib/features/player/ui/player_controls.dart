import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../media_player.dart';
import 'player_menus.dart';
import 'seek_bar.dart';

const skipStep = Duration(seconds: 10);

/// Seeks by [step], staying inside the file.
void skip(MediaPlayer player, Duration step) {
  final playback = player.playback.value;
  var target = playback.position + step;
  if (target < Duration.zero) target = Duration.zero;
  if (target > playback.duration) target = playback.duration;
  player.seek(target);
}

void toggleMute(MediaPlayer player) =>
    player.setVolume(player.playback.value.volume == 0 ? 100 : 0);

/// The seek bar and the buttons under it.
class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.player,
    this.fullscreen = false,
    this.onFullscreen,
  });

  final MediaPlayer player;
  final bool fullscreen;

  /// Null hides the button (audio).
  final VoidCallback? onFullscreen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final desktop = defaultTargetPlatform == TargetPlatform.windows;
    return ValueListenableBuilder(
      valueListenable: player.playback,
      builder: (context, playback, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SeekBar(
            position: playback.position,
            duration: playback.duration,
            onSeek: player.seek,
          ),
          LayoutBuilder(
            builder: (context, constraints) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SpeedMenu(rate: playback.rate, onSelected: player.setRate),
                IconButton(
                  tooltip: l10n.skipBack,
                  icon: const Icon(FluentIcons.skip_back_10_24_regular),
                  onPressed: () => skip(player, -skipStep),
                ),
                IconButton.filled(
                  tooltip: playback.playing ? l10n.pause : l10n.play,
                  iconSize: 32,
                  padding: const EdgeInsets.all(12),
                  icon: Icon(
                    playback.playing
                        ? FluentIcons.pause_32_filled
                        : FluentIcons.play_32_filled,
                  ),
                  onPressed: player.playOrPause,
                ),
                IconButton(
                  tooltip: l10n.skipForward,
                  icon: const Icon(FluentIcons.skip_forward_10_24_regular),
                  onPressed: () => skip(player, skipStep),
                ),
                if (playback.subtitles.isNotEmpty)
                  SubtitleMenu(
                    options: playback.subtitles,
                    selected: playback.subtitleId,
                    onSelected: player.setSubtitle,
                  ),
                if (desktop) ...[
                  IconButton(
                    tooltip: playback.volume == 0 ? l10n.unmute : l10n.mute,
                    icon: Icon(
                      playback.volume == 0
                          ? FluentIcons.speaker_mute_24_regular
                          : FluentIcons.speaker_2_24_regular,
                    ),
                    onPressed: () => toggleMute(player),
                  ),
                  if (constraints.maxWidth >= 560)
                    SizedBox(
                      width: 100,
                      child: Slider(
                        max: 100,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        value: playback.volume.clamp(0, 100),
                        onChanged: player.setVolume,
                      ),
                    ),
                ],
                if (onFullscreen case final onFullscreen?)
                  IconButton(
                    tooltip: fullscreen
                        ? l10n.exitFullscreen
                        : l10n.fullscreen,
                    icon: Icon(
                      fullscreen
                          ? FluentIcons.full_screen_minimize_24_regular
                          : FluentIcons.full_screen_maximize_24_regular,
                    ),
                    onPressed: onFullscreen,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

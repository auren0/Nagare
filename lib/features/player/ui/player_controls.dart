import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../media_player.dart';
import 'player_menus.dart';
import 'seek_bar.dart';
import 'volume_button.dart';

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
    this.onInteraction,
  });

  final MediaPlayer player;
  final bool fullscreen;

  /// Null hides the button (audio).
  final VoidCallback? onFullscreen;

  /// Called while a popup of the controls is in use.
  final VoidCallback? onInteraction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
            builder: (context, constraints) {
              // A phone held upright: smaller buttons, less space around.
              final compact = constraints.maxWidth < 480;
              final gap = SizedBox(width: compact ? 0 : 12);
              // Two equal sides keep the play button in the exact middle.
              final row = Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (playback.subtitles.isNotEmpty)
                          SubtitleMenu(
                            options: playback.subtitles,
                            selected: playback.subtitleId,
                            onSelected: player.setSubtitle,
                          ),
                        const Spacer(),
                        SpeedMenu(
                          rate: playback.rate,
                          onSelected: player.setRate,
                        ),
                      ],
                    ),
                  ),
                  gap,
                  IconButton(
                    tooltip: l10n.skipBack,
                    icon: const Icon(FluentIcons.skip_back_10_24_regular),
                    onPressed: () => skip(player, -skipStep),
                  ),
                  gap,
                  IconButton.filled(
                    tooltip: playback.playing ? l10n.pause : l10n.play,
                    iconSize: 32,
                    padding: EdgeInsets.all(compact ? 8 : 12),
                    // Compact density would squash it into an oval.
                    visualDensity: VisualDensity.standard,
                    icon: Icon(
                      playback.playing
                          ? FluentIcons.pause_32_filled
                          : FluentIcons.play_32_filled,
                    ),
                    onPressed: player.playOrPause,
                  ),
                  gap,
                  IconButton(
                    tooltip: l10n.skipForward,
                    icon: const Icon(FluentIcons.skip_forward_10_24_regular),
                    onPressed: () => skip(player, skipStep),
                  ),
                  gap,
                  Expanded(
                    child: Row(
                      children: [
                        VolumeButton(
                          player: player,
                          onInteraction: onInteraction,
                        ),
                        const Spacer(),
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
              );
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 24),
                child: compact
                    ? IconButtonTheme(
                        data: IconButtonThemeData(
                          style: IconButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        child: row,
                      )
                    : row,
              );
            },
          ),
        ],
      ),
    );
  }
}

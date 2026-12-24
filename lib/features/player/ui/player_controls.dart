import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/widgets/filled_icon_style.dart';
import '../../../l10n/app_localizations.dart';
import '../media_player.dart';
import 'player_menus.dart';
import 'seek_bar.dart';
import 'volume_button.dart';

const skipStep = Duration(seconds: 10);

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
            onScrub: player.scrub,
            onSeek: player.seek,
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              // A phone held upright: smaller buttons, less space around.
              final compact = constraints.maxWidth < 480;
              final gap = SizedBox(width: compact ? 0 : 12);
              // Play is the one most used: room around it on any width.
              const around = SizedBox(width: 16);
              // The narrowest phones have no room for full-size buttons.
              final tight = constraints.maxWidth < 344;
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
                    onPressed: () => player.skip(-skipStep),
                  ),
                  around,
                  IconButton.filled(
                    tooltip: playback.playing ? l10n.pause : l10n.play,
                    iconSize: 38,
                    padding: EdgeInsets.zero,
                    // Compact density would squash it into an oval, and the
                    // narrow buttons' size would shrink it.
                    visualDensity: VisualDensity.standard,
                    style: filledIconStyle(context).copyWith(
                      fixedSize: WidgetStatePropertyAll(
                        Size.square(compact ? 56 : 66),
                      ),
                      minimumSize: WidgetStatePropertyAll(
                        Size.square(compact ? 56 : 66),
                      ),
                    ),
                    icon: Icon(
                      playback.playing
                          ? FluentIcons.pause_32_filled
                          : FluentIcons.play_32_filled,
                    ),
                    onPressed: player.playOrPause,
                  ),
                  around,
                  IconButton(
                    tooltip: l10n.skipForward,
                    icon: const Icon(FluentIcons.skip_forward_10_24_regular),
                    onPressed: () => player.skip(skipStep),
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
                            icon: _FullscreenIcon(fullscreen),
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
                            padding: tight ? EdgeInsets.zero : null,
                            fixedSize: tight ? const Size.square(32) : null,
                            minimumSize: tight ? const Size.square(32) : null,
                            tapTargetSize: tight
                                ? MaterialTapTargetSize.shrinkWrap
                                : null,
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

/// Turns into place: the layouts on both sides of the change have their own
/// button, so the new one animates in.
class _FullscreenIcon extends StatelessWidget {
  const _FullscreenIcon(this.fullscreen);

  final bool fullscreen;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    key: ValueKey(fullscreen),
    tween: Tween<double>(begin: 0, end: 1),
    duration: motion(context, 260),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.scale(scale: 0.6 + 0.4 * value, child: child),
    ),
    child: Icon(
      fullscreen
          ? FluentIcons.full_screen_minimize_24_regular
          : FluentIcons.full_screen_maximize_24_regular,
    ),
  );
}

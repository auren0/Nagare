import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../media_player.dart';
import 'player_controls.dart';
import 'player_menus.dart';

/// The keys of keyboards and headsets that are there only for media.
Map<LogicalKeyboardKey, VoidCallback> mediaKeys(MediaPlayer player) => {
  LogicalKeyboardKey.mediaPlayPause: player.playOrPause,
  // Some headsets and keyboards send these apart from play/pause.
  LogicalKeyboardKey.mediaPlay: () {
    if (!player.playback.value.playing) player.playOrPause();
  },
  LogicalKeyboardKey.mediaPause: player.pause,
  LogicalKeyboardKey.mediaStop: player.pause,
};

/// Keyboard: Space/K play, arrows and J/L seek and volume, M mute,
/// F fullscreen, [ ] speed, Esc back.
class PlayerShortcuts extends StatelessWidget {
  const PlayerShortcuts({
    super.key,
    required this.player,
    required this.onFullscreen,
    required this.onEscape,
    required this.child,
  });

  final MediaPlayer player;
  final VoidCallback? onFullscreen;
  final VoidCallback onEscape;
  final Widget child;

  void _volume(double step) => player.setVolume(
    (player.playback.value.volume + step).clamp(0, 100).toDouble(),
  );

  void _speed(int step) {
    final index = speeds.indexOf(player.playback.value.rate);
    if (index < 0) return;
    player.setRate(speeds[(index + step).clamp(0, speeds.length - 1)]);
  }

  @override
  Widget build(BuildContext context) {
    final keys = <LogicalKeyboardKey, VoidCallback>{
      LogicalKeyboardKey.space: player.playOrPause,
      LogicalKeyboardKey.keyK: player.playOrPause,
      ...mediaKeys(player),
      LogicalKeyboardKey.arrowLeft: () => skip(player, -skipStep),
      LogicalKeyboardKey.keyJ: () => skip(player, -skipStep),
      LogicalKeyboardKey.arrowRight: () => skip(player, skipStep),
      LogicalKeyboardKey.keyL: () => skip(player, skipStep),
      LogicalKeyboardKey.arrowUp: () => _volume(5),
      LogicalKeyboardKey.arrowDown: () => _volume(-5),
      LogicalKeyboardKey.keyM: () => toggleMute(player),
      LogicalKeyboardKey.keyF: ?onFullscreen,
      LogicalKeyboardKey.bracketLeft: () => _speed(-1),
      LogicalKeyboardKey.bracketRight: () => _speed(1),
      LogicalKeyboardKey.escape: onEscape,
    };
    return CallbackShortcuts(
      bindings: {
        for (final MapEntry(:key, :value) in keys.entries)
          SingleActivator(key): value,
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}

import 'package:flutter/services.dart';

import '../media_controls.dart';
import 'engine.g.dart';

/// A MediaSession and its notification, see NowPlayingSession.kt.
class AndroidMediaControls implements MediaControls, PlaybackEvents {
  AndroidMediaControls({PlaybackHostApi? host})
    : _host = host ?? PlaybackHostApi() {
    PlaybackEvents.setUp(this);
  }

  final PlaybackHostApi _host;

  @override
  MediaCommandHandler? onCommand;

  @override
  Future<void> show(NowPlaying now) => _guard(
    () => _host.update(
      NowPlayingMessage(
        title: now.title,
        artist: now.artist,
        artworkUrl: now.artworkUrl,
        positionMs: now.position.inMilliseconds,
        durationMs: now.duration.inMilliseconds,
        playing: now.playing,
        speed: now.speed,
        channel: now.channel,
        playLabel: now.playLabel,
        pauseLabel: now.pauseLabel,
        backLabel: now.backLabel,
        forwardLabel: now.forwardLabel,
      ),
    ),
  );

  @override
  Future<void> hide() => _guard(_host.clear);

  @override
  void onControl(PlaybackCommandMessage command, int positionMs) =>
      onCommand?.call(
        MediaCommand.values.byName(command.name),
        Duration(milliseconds: positionMs),
      );

  /// Playback must not break because a notification cannot be shown.
  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } on PlatformException catch (_) {}
  }
}

/// The system's media notification and lock-screen controls.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum MediaCommand { play, pause, stop, seek, rewind, forward }

class NowPlaying {
  const NowPlaying({
    required this.title,
    required this.position,
    required this.duration,
    required this.playing,
    required this.speed,
    required this.channel,
    required this.playLabel,
    required this.pauseLabel,
    required this.backLabel,
    required this.forwardLabel,
    this.artist,
    this.artworkUrl,
  });

  final String title;
  final String? artist;
  final String? artworkUrl;
  final Duration position;
  final Duration duration;
  final bool playing;
  final double speed;

  /// Name of the notification channel and labels, in the app's language.
  final String channel;
  final String playLabel;
  final String pauseLabel;
  final String backLabel;
  final String forwardLabel;
}

typedef MediaCommandHandler = void Function(
  MediaCommand command,
  Duration position,
);

abstract interface class MediaControls {
  /// Buttons of the notification, the lock screen and headsets.
  set onCommand(MediaCommandHandler? handler);

  Future<void> show(NowPlaying now);

  Future<void> hide();
}

/// Null where the system has no such controls.
final mediaControlsProvider = Provider<MediaControls?>((ref) => null);

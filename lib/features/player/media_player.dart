import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class SubtitleOption {
  const SubtitleOption(this.id, {this.title, this.language});

  final String id;
  final String? title;
  final String? language;
}

enum PlaybackError { missing, unplayable }

/// What the player is doing right now.
@immutable
class Playback {
  const Playback({
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.playing = false,
    this.buffering = false,
    this.completed = false,
    this.landscape = true,
    this.rate = 1,
    this.volume = 100,
    this.subtitles = const [],
    this.subtitleId,
    this.error,
  });

  final Duration position;
  final Duration duration;
  final bool playing;
  final bool buffering;
  final bool completed;

  /// The picture is wider than tall.
  final bool landscape;
  final double rate;

  /// 0..100
  final double volume;
  final List<SubtitleOption> subtitles;

  /// Null means subtitles are off.
  final String? subtitleId;
  final PlaybackError? error;

  Playback copyWith({
    Duration? position,
    Duration? duration,
    bool? playing,
    bool? buffering,
    bool? completed,
    bool? landscape,
    double? rate,
    double? volume,
    List<SubtitleOption>? subtitles,
    String? Function()? subtitleId,
    PlaybackError? error,
  }) => Playback(
    position: position ?? this.position,
    duration: duration ?? this.duration,
    playing: playing ?? this.playing,
    buffering: buffering ?? this.buffering,
    completed: completed ?? this.completed,
    landscape: landscape ?? this.landscape,
    rate: rate ?? this.rate,
    volume: volume ?? this.volume,
    subtitles: subtitles ?? this.subtitles,
    subtitleId: subtitleId == null ? this.subtitleId : subtitleId(),
    error: error ?? this.error,
  );
}

/// The one player of the app.
abstract interface class MediaPlayer {
  ValueListenable<Playback> get playback;

  /// Starts playing a file path or content URI.
  Future<void> open(String path, {Duration start = Duration.zero});

  Future<void> playOrPause();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setRate(double rate);
  Future<void> setVolume(double volume);

  /// Null turns subtitles off.
  Future<void> setSubtitle(String? id);

  Future<void> stop();

  /// The picture with its subtitles, without controls.
  Widget videoView({Key? key});

  Future<void> dispose();
}

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:nagare/features/player/media_player.dart';

/// Plays nothing and writes down what was asked.
class FakeMediaPlayer implements MediaPlayer {
  final state = ValueNotifier(const Playback());

  /// The path of the open file, null after stop.
  String? path;
  Duration? start;

  @override
  ValueListenable<Playback> get playback => state;

  @override
  Future<void> open(String path, {Duration start = Duration.zero}) async {
    this.path = path;
    this.start = start;
    state.value = Playback(
      duration: const Duration(minutes: 4),
      position: start,
      playing: true,
    );
  }

  @override
  Future<void> playOrPause() async =>
      state.value = state.value.copyWith(playing: !state.value.playing);

  @override
  Future<void> pause() async =>
      state.value = state.value.copyWith(playing: false);

  @override
  Future<void> seek(Duration position) async =>
      state.value = state.value.copyWith(position: position);

  /// Places scrubbed over while dragging.
  final scrubbed = <Duration>[];

  @override
  Future<void> scrub(Duration position) async {
    scrubbed.add(position);
    await seek(position);
  }

  @override
  Future<void> skip(Duration step) async {
    var to = state.value.position + step;
    if (to < Duration.zero) to = Duration.zero;
    if (to > state.value.duration) to = state.value.duration;
    await seek(to);
  }

  @override
  Future<void> setRate(double rate) async =>
      state.value = state.value.copyWith(rate: rate);

  @override
  Future<void> setVolume(double volume) async =>
      state.value = state.value.copyWith(volume: volume);

  @override
  Future<void> setSubtitle(String? id) async =>
      state.value = state.value.copyWith(subtitleId: () => id);

  @override
  Future<void> stop() async => path = null;

  @override
  Widget videoView({Key? key, bool subtitles = true}) => SizedBox(key: key);

  @override
  Future<void> dispose() async {}
}

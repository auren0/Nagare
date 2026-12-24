import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'media_player.dart';

class MediaKitPlayer implements MediaPlayer {
  MediaKitPlayer() {
    final stream = _player.stream;
    _subscriptions = [
      stream.position.listen((v) => _update((p) => p.copyWith(position: v))),
      stream.duration.listen((v) => _update((p) => p.copyWith(duration: v))),
      stream.playing.listen((v) => _update((p) => p.copyWith(playing: v))),
      stream.buffering.listen((v) => _update((p) => p.copyWith(buffering: v))),
      stream.completed.listen((v) => _update((p) => p.copyWith(completed: v))),
      stream.rate.listen((v) => _update((p) => p.copyWith(rate: v))),
      stream.volume.listen((v) => _update((p) => p.copyWith(volume: v))),
      stream.videoParams.listen(_onVideo),
      stream.tracks.listen(_onTracks),
      // Some errors do not stop playback; only a file that never loaded counts.
      stream.error.listen((_) {
        if (_player.state.duration == Duration.zero) {
          _update((p) => p.copyWith(error: PlaybackError.unplayable));
        }
      }),
    ];
  }

  final _player = Player();
  late final _video = VideoController(_player);
  final _playback = ValueNotifier(const Playback());
  late final List<StreamSubscription<Object?>> _subscriptions;
  bool _subtitleChosen = false;

  @override
  ValueListenable<Playback> get playback => _playback;

  void _update(Playback Function(Playback) change) =>
      _playback.value = change(_playback.value);

  void _onVideo(VideoParams params) {
    final width = params.dw;
    final height = params.dh;
    if (width == null || height == null) return;
    if (width == 0 || height == 0) return;
    final turned = (params.rotate ?? 0) % 180 != 0;
    _update(
      (p) => p.copyWith(aspect: turned ? height / width : width / height),
    );
  }

  void _onTracks(Tracks tracks) {
    final options = [
      for (final track in tracks.subtitle)
        if (track.id != 'auto' && track.id != 'no')
          SubtitleOption(
            track.id,
            title: track.title,
            language: track.language,
          ),
    ];
    _update((p) => p.copyWith(subtitles: options));
    if (!_subtitleChosen && options.isNotEmpty) {
      unawaited(setSubtitle(options.first.id));
    }
  }

  @override
  Future<void> open(String path, {Duration start = Duration.zero}) async {
    _subtitleChosen = false;
    _playback.value = Playback(volume: _playback.value.volume);
    if (!path.startsWith('content://') && !File(path).existsSync()) {
      _update((p) => p.copyWith(error: PlaybackError.missing));
      return;
    }
    // The video output must exist before the file is opened.
    _video;
    await _player.setRate(1);
    await _player.open(
      Media(path, start: start == Duration.zero ? null : start),
    );
  }

  @override
  Future<void> playOrPause() => _player.playOrPause();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setRate(double rate) => _player.setRate(rate);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setSubtitle(String? id) async {
    _subtitleChosen = true;
    final track = _player.state.tracks.subtitle
        .where((track) => track.id == id)
        .firstOrNull;
    await _player.setSubtitleTrack(track ?? SubtitleTrack.no());
    _update((p) => p.copyWith(subtitleId: () => track?.id));
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Widget videoView({Key? key, bool subtitles = true}) => Video(
    key: key,
    controller: _video,
    controls: NoVideoControls,
    subtitleViewConfiguration: SubtitleViewConfiguration(visible: subtitles),
    // It plays on in the background; the notification stops it.
    pauseUponEnteringBackgroundMode: false,
  );

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
  }
}

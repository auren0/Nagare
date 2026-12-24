import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'media_player.dart';
import 'ui/subtitle_overlay.dart';

class MediaKitPlayer implements MediaPlayer {
  MediaKitPlayer() {
    final stream = _player.stream;
    _subscriptions = [
      // While a jump is on its way, the old place must not come back.
      stream.position.listen((v) {
        if (!_seeking) _update((p) => p.copyWith(position: v));
      }),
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

  /// The shorter side of the picture, 0 without one.
  int _side = 0;
  int _jumps = 0;
  bool _seeking = false;
  bool _disposed = false;

  @override
  ValueListenable<Playback> get playback => _playback;

  void _update(Playback Function(Playback) change) =>
      _playback.value = change(_playback.value);

  void _onVideo(VideoParams params) {
    final width = params.dw;
    final height = params.dh;
    if (width == null || height == null) return;
    if (width == 0 || height == 0) return;
    _side = width < height ? width : height;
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
    _side = 0;
    _jumps++;
    _seeking = false;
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

  /// An exact jump decodes everything from the last keyframe on. That is quick
  /// enough only on a computer and up to 1080p (measured: a 4K file takes
  /// 0.8 s there and 4 s on a phone, a keyframe jump 0.06 and 0.4 s).
  bool get _exact => _side == 0 || (!Platform.isAndroid && _side <= 1080);

  @override
  Future<void> seek(Duration position) => _jump(position, exact: _exact);

  @override
  Future<void> scrub(Duration position) => _jump(position, exact: false);

  @override
  Future<void> skip(Duration step) {
    final now = _playback.value;
    var to = now.position + step;
    if (to < Duration.zero) to = Duration.zero;
    if (to > now.duration) to = now.duration;
    return _jump(to, exact: _exact, step: step);
  }

  Future<void> _jump(Duration to, {required bool exact, Duration? step}) async {
    final jump = ++_jumps;
    _seeking = true;
    _update((p) => p.copyWith(position: to, completed: false));
    final mpv = _player.platform! as NativePlayer;
    // Only media_kit's own seek takes the player out of "completed".
    if (exact || _player.state.completed) {
      await _player.seek(to);
    } else {
      // By keyframes, "forward" has to be told apart from a place: the frame
      // before the place may be behind where we are.
      final (value, mode) = step == null
          ? (to, 'absolute+keyframes')
          : (step, 'relative+keyframes');
      await mpv.command(['seek', '${value.inMilliseconds / 1000}', mode]);
    }
    await _settle(jump, mpv);
  }

  /// Waits until mpv has arrived, then takes its word for the position.
  Future<void> _settle(int jump, NativePlayer mpv) async {
    final watch = Stopwatch()..start();
    var started = false;
    while (jump == _jumps && !_disposed && watch.elapsed.inSeconds < 10) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      if (jump != _jumps || _disposed) return;
      final seeking = await mpv.getProperty('seeking') == 'yes';
      started |= seeking;
      if (!seeking && (started || watch.elapsedMilliseconds > 150)) break;
    }
    if (jump != _jumps || _disposed) return;
    final seconds = double.tryParse(await mpv.getProperty('time-pos'));
    if (jump != _jumps || _disposed) return;
    _seeking = false;
    if (seconds != null) {
      final at = Duration(milliseconds: (seconds * 1000).round());
      _update((p) => p.copyWith(position: at));
    }
  }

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
  Widget videoView({Key? key, bool subtitles = true}) => Stack(
    key: key,
    fit: StackFit.expand,
    children: [
      Video(
        controller: _video,
        controls: NoVideoControls,
        // Ours are drawn over it, in the size chosen in the settings.
        subtitleViewConfiguration: const SubtitleViewConfiguration(
          visible: false,
        ),
        // It plays on in the background; the notification stops it.
        pauseUponEnteringBackgroundMode: false,
      ),
      if (subtitles)
        SubtitleOverlay(
          lines: _player.stream.subtitle,
          now: _player.state.subtitle,
        ),
    ],
  );

  @override
  Future<void> dispose() async {
    _disposed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
  }
}

import 'dart:async';

import '../../core/models/library_item.dart';
import '../../engine/media_controls.dart';
import '../../l10n/app_localizations.dart';
import 'media_player.dart';

/// How far "back" and "forward" of the notification jump.
const _skip = Duration(seconds: 10);

/// The system moves the position by itself; only a jump is sent again.
const _drift = Duration(seconds: 2);

/// Mirrors the player into the system's media controls while [item] is open.
class NowPlayingSync {
  NowPlayingSync({
    required this.player,
    required this.controls,
    required this.item,
    required this.strings,
    Duration Function()? clock,
  }) : _clock = clock ?? _monotonic() {
    controls.onCommand = _onCommand;
    player.playback.addListener(_onPlayback);
    _onPlayback();
  }

  final MediaPlayer player;
  final MediaControls controls;
  final LibraryItem item;
  final AppLocalizations Function() strings;
  final Duration Function() _clock;

  Playback? _sent;
  Duration _sentAt = Duration.zero;
  bool _hidden = false;

  static Duration Function() _monotonic() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  void _onPlayback() {
    final now = player.playback.value;
    // Nothing to show until the file has loaded.
    if (now.duration == Duration.zero || now.error != null) return;
    // After the notification is gone, only playing again brings it back.
    if (_hidden && !now.playing) return;
    if (!_changed(now)) return;
    _hidden = false;
    _sent = now;
    _sentAt = _clock();
    final l10n = strings();
    unawaited(
      controls.show(
        NowPlaying(
          title: item.title,
          artist: item.uploader ?? item.source,
          artworkUrl: item.thumbnailUrl,
          position: now.position,
          duration: now.duration,
          playing: now.playing && !now.completed,
          speed: now.rate,
          channel: l10n.channelPlayback,
          playLabel: l10n.play,
          pauseLabel: l10n.pause,
          backLabel: l10n.skipBack,
          forwardLabel: l10n.skipForward,
        ),
      ),
    );
  }

  bool _changed(Playback now) {
    final sent = _sent;
    if (sent == null ||
        sent.playing != now.playing ||
        sent.completed != now.completed ||
        sent.duration != now.duration ||
        sent.rate != now.rate) {
      return true;
    }
    final expected = sent.playing
        ? sent.position + (_clock() - _sentAt) * sent.rate
        : sent.position;
    return (now.position - expected).abs() > _drift;
  }

  void _onCommand(MediaCommand command, Duration position) {
    final now = player.playback.value;
    switch (command) {
      case MediaCommand.play:
        if (now.completed) unawaited(player.seek(Duration.zero));
        if (!now.playing || now.completed) unawaited(player.playOrPause());
      case MediaCommand.pause:
        unawaited(player.pause());
      case MediaCommand.seek:
        _seek(position);
      case MediaCommand.rewind:
        unawaited(player.skip(-_skip));
      case MediaCommand.forward:
        unawaited(player.skip(_skip));
      case MediaCommand.stop:
        unawaited(player.pause());
        _hide();
    }
  }

  void _seek(Duration position) {
    final length = player.playback.value.duration;
    unawaited(
      player.seek(
        position < Duration.zero
            ? Duration.zero
            : (position > length ? length : position),
      ),
    );
  }

  void _hide() {
    _hidden = true;
    _sent = null;
    unawaited(controls.hide());
  }

  void dispose() {
    player.playback.removeListener(_onPlayback);
    controls.onCommand = null;
    _hide();
  }
}

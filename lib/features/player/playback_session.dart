import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../core/models/library_item.dart';
import '../../core/models/media.dart';
import '../../engine/media_controls.dart';
import '../../engine/screen_controls.dart';
import '../library/providers.dart';
import '../settings/providers.dart';
import 'media_player.dart';
import 'now_playing.dart';
import 'playback_positions.dart';
import 'providers.dart';

/// How often the place in the file is written down.
const _saveEvery = Duration(seconds: 5);

/// The file the one player has open, wherever it is shown: on the player
/// screen, in the mini-player or in the small window. Null when nothing is.
class PlaybackSession extends Notifier<LibraryItem?> {
  MediaPlayer? _player;
  late PlaybackPositions _positions;
  ScreenControls? _screen;
  NowPlayingSync? _nowPlaying;
  AppLifecycleListener? _lifecycle;
  Duration _saved = Duration.zero;
  (bool, double) _pip = (false, 0);

  @override
  LibraryItem? build() {
    _positions = ref.watch(playbackPositionsProvider);
    _screen = ref.watch(screenControlsProvider);
    _screen?.onPipClosed = pause;
    // A file removed from the library is not played on.
    ref.listen(libraryProvider, (_, next) {
      final items = next.value;
      final open = state;
      if (items != null && open != null && !items.any((i) => i.id == open.id)) {
        unawaited(close());
      }
    });
    ref.onDispose(_detach);
    return null;
  }

  /// Starts [item] unless it is the one already open.
  void open(LibraryItem item) {
    final current = _player?.playback.value;
    if (state?.id == item.id &&
        current != null &&
        current.error == null &&
        !current.completed) {
      return;
    }
    _save();
    _detach();
    final player = ref.read(mediaPlayerProvider);
    _player = player;
    state = item;
    _saved = Duration.zero;
    // Resets the playback value before it first waits.
    unawaited(player.open(item.path ?? '', start: _positions.read(item.id)));
    player.playback.addListener(_onPlayback);
    final controls = ref.read(mediaControlsProvider);
    if (controls != null) {
      _nowPlaying = NowPlayingSync(
        player: player,
        controls: controls,
        item: item,
        strings: () => appStrings(ref.read(localeProvider)),
      );
    }
    _lifecycle = AppLifecycleListener(
      onInactive: _save,
      // The activity is gone but the process may live on: do not play unseen,
      // unless the notification is there to stop it.
      onDetach: () {
        if (_nowPlaying == null) pause();
      },
    );
    _onPlayback();
  }

  void pause() => unawaited(_player?.pause());

  Future<void> close() async {
    if (state == null) return;
    _save();
    _detach();
    state = null;
    await _player?.stop();
  }

  void _detach() {
    _player?.playback.removeListener(_onPlayback);
    _lifecycle?.dispose();
    _lifecycle = null;
    _nowPlaying?.dispose();
    _nowPlaying = null;
    _setPip(false, _pip.$2);
  }

  void _onPlayback() {
    final playback = _player!.playback.value;
    final item = state!;
    _setPip(
      item.kind == MediaKind.video &&
          playback.playing &&
          playback.error == null,
      playback.aspect,
    );
    if (playback.completed) {
      _positions.clear(item.id);
    } else if ((playback.position - _saved).abs() >= _saveEvery) {
      _save();
    }
  }

  void _setPip(bool allowed, double aspect) {
    if (_pip == (allowed, aspect)) return;
    _pip = (allowed, aspect);
    unawaited(_screen?.setPip(allowed: allowed, aspectRatio: aspect));
  }

  void _save() {
    final item = state;
    final playback = _player?.playback.value;
    if (item == null || playback == null || playback.completed) return;
    _saved = playback.position;
    _positions.save(item.id, playback.position, playback.duration);
  }
}

final playbackSessionProvider = NotifierProvider<PlaybackSession, LibraryItem?>(
  PlaybackSession.new,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/settings_store.dart';
import 'media_kit_player.dart';
import 'media_player.dart';
import 'playback_positions.dart';

/// Created on first use and shared by every screen that plays something.
final mediaPlayerProvider = Provider<MediaPlayer>((ref) {
  final player = MediaKitPlayer();
  ref.onDispose(player.dispose);
  return player;
});

final playbackPositionsProvider = Provider<PlaybackPositions>(
  (ref) => PlaybackPositions(ref.watch(settingsStoreProvider)),
);

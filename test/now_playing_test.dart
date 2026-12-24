import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/library_item.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/engine/media_controls.dart';
import 'package:nagare/features/player/now_playing.dart';
import 'package:nagare/l10n/app_localizations.dart';

import 'fake_player.dart';

class _Controls implements MediaControls {
  final shown = <NowPlaying>[];
  int hidden = 0;

  @override
  MediaCommandHandler? onCommand;

  @override
  Future<void> show(NowPlaying now) async => shown.add(now);

  @override
  Future<void> hide() async => hidden++;
}

void main() {
  late FakeMediaPlayer player;
  late _Controls controls;
  late NowPlayingSync sync;
  var time = Duration.zero;

  setUp(() async {
    time = Duration.zero;
    player = FakeMediaPlayer();
    controls = _Controls();
    await player.open('file');
    sync = NowPlayingSync(
      player: player,
      controls: controls,
      item: LibraryItem(
        id: '1',
        title: 'Song',
        kind: MediaKind.audio,
        addedAt: DateTime(2026),
      ),
      strings: () => lookupAppLocalizations(const Locale('en')),
      clock: () => time,
    );
  });

  test('sends changes and jumps, not every tick of the position', () async {
    expect(controls.shown.single.title, 'Song');
    time = const Duration(seconds: 5);
    await player.seek(const Duration(seconds: 5));
    expect(controls.shown, hasLength(1));
    await player.seek(const Duration(minutes: 2));
    expect(controls.shown, hasLength(2));
    await player.pause();
    expect(controls.shown.last.playing, isFalse);
  });

  test('commands move inside the file', () async {
    controls.onCommand!(MediaCommand.rewind, Duration.zero);
    expect(player.state.value.position, Duration.zero);
    controls.onCommand!(MediaCommand.forward, Duration.zero);
    expect(player.state.value.position, const Duration(seconds: 10));
    controls.onCommand!(MediaCommand.seek, const Duration(hours: 1));
    expect(player.state.value.position, const Duration(minutes: 4));
    controls.onCommand!(MediaCommand.pause, Duration.zero);
    controls.onCommand!(MediaCommand.play, Duration.zero);
    expect(player.state.value.playing, isTrue);
  });

  test('stop hides until the file plays again; dispose hides', () async {
    controls.onCommand!(MediaCommand.stop, Duration.zero);
    expect(controls.hidden, 1);
    final sent = controls.shown.length;
    await player.seek(const Duration(minutes: 1));
    expect(controls.shown, hasLength(sent));
    await player.playOrPause();
    expect(controls.shown, hasLength(sent + 1));
    sync.dispose();
    expect(controls.hidden, 2);
  });
}

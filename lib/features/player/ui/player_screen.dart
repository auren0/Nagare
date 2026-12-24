import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/empty_state.dart';
import '../../../core/models/library_item.dart';
import '../../../core/models/media.dart';
import '../../../engine/media_controls.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/providers.dart';
import '../media_player.dart';
import '../now_playing.dart';
import '../playback_positions.dart';
import '../providers.dart';
import 'audio_view.dart';
import 'fullscreen_view.dart';
import 'player_controls.dart';
import 'player_shortcuts.dart';

/// How often the place in the file is written down.
const _saveEvery = Duration(seconds: 5);

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final MediaPlayer _player;
  late final PlaybackPositions _positions;
  late final AppLifecycleListener _lifecycle;
  final _videoKey = GlobalKey();
  NowPlayingSync? _nowPlaying;
  AppLocalizations? _l10n;

  LibraryItem? _item;
  bool _notFound = false;
  bool _fullscreen = false;
  Duration _saved = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = ref.read(mediaPlayerProvider);
    _positions = ref.read(playbackPositionsProvider);
    _player.playback.addListener(_onPlayback);
    _lifecycle = AppLifecycleListener(
      onInactive: _save,
      // The activity is gone but the process may live on: do not play unseen,
      // unless the notification is there to stop it.
      onDetach: () {
        if (_nowPlaying == null) _player.pause();
      },
    );
    ref.listenManual(
      libraryProvider,
      (_, next) => _open(next.value),
      fireImmediately: true,
    );
  }

  void _open(List<LibraryItem>? items) {
    if (_item != null || items == null) return;
    final item = items.where((item) => item.id == widget.itemId).firstOrNull;
    final path = item?.path;
    setState(() {
      _item = item;
      _notFound = item == null;
    });
    if (item != null) {
      unawaited(_player.open(path ?? '', start: _positions.read(item.id)));
      _attachControls();
    }
  }

  /// The system's controls need the file and the language of the screen.
  void _attachControls() {
    final item = _item;
    final controls = ref.read(mediaControlsProvider);
    if (_nowPlaying != null || item == null || controls == null) return;
    if (_l10n == null) return;
    _nowPlaying = NowPlayingSync(
      player: _player,
      controls: controls,
      item: item,
      strings: () => _l10n!,
    );
  }

  void _onPlayback() {
    final playback = _player.playback.value;
    if (playback.completed) {
      _positions.clear(widget.itemId);
    } else if ((playback.position - _saved).abs() >= _saveEvery) {
      _save();
    }
  }

  void _save() {
    final playback = _player.playback.value;
    if (_item == null || playback.completed) return;
    _saved = playback.position;
    _positions.save(widget.itemId, playback.position, playback.duration);
  }

  void _setFullscreen(bool value) {
    if (value == _fullscreen) return;
    setState(() => _fullscreen = value);
    // On the desktop "fullscreen" is only the window without the bars.
    if (defaultTargetPlatform != TargetPlatform.android) return;
    SystemChrome.setEnabledSystemUIMode(
      value ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
    SystemChrome.setPreferredOrientations([
      if (value && _player.playback.value.landscape) ...[
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
    ]);
  }

  @override
  void dispose() {
    _save();
    _player.playback.removeListener(_onPlayback);
    _lifecycle.dispose();
    _nowPlaying?.dispose();
    if (_item != null) unawaited(_player.stop());
    if (_fullscreen && defaultTargetPlatform == TargetPlatform.android) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([]);
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = AppLocalizations.of(context);
    _attachControls();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = _item;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_notFound ? l10n.notFound : '')),
      );
    }
    final video = item.kind == MediaKind.video;
    return PopScope(
      canPop: !_fullscreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setFullscreen(false);
      },
      child: PlayerShortcuts(
        player: _player,
        onFullscreen: video ? () => _setFullscreen(!_fullscreen) : null,
        onEscape: () => _fullscreen
            ? _setFullscreen(false)
            : Navigator.of(context).maybePop(),
        child: ValueListenableBuilder(
          valueListenable: _player.playback,
          // Only a change of the error rebuilds the screen.
          builder: (context, playback, _) => _content(item, playback.error),
        ),
      ),
    );
  }

  Widget _content(LibraryItem item, PlaybackError? error) {
    final l10n = AppLocalizations.of(context);
    final appBar = AppBar(
      title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    if (error != null) {
      return Scaffold(
        appBar: appBar,
        body: Center(
          child: EmptyState(
            icon: FluentIcons.error_circle_24_regular,
            text: error == PlaybackError.missing
                ? l10n.fileMissing
                : l10n.cannotPlay,
          ),
        ),
      );
    }
    if (item.kind == MediaKind.audio) {
      return Scaffold(
        appBar: appBar,
        body: AudioView(item: item, player: _player),
      );
    }
    final picture = _player.videoView(key: _videoKey);
    final size = MediaQuery.sizeOf(context);
    // A phone on its side has no room for bars around the picture.
    if (_fullscreen || (size.width > size.height && size.height < 500)) {
      return FullscreenView(
        title: item.title,
        player: _player,
        video: picture,
        fullscreen: _fullscreen,
        onFullscreen: () => _setFullscreen(!_fullscreen),
      );
    }
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: picture,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Keys belong to the shortcuts, not to a focused button.
            ExcludeFocus(
              child: PlayerControls(
                player: _player,
                onFullscreen: () => _setFullscreen(true),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

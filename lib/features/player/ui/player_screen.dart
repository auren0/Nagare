import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/empty_state.dart';
import '../../../core/models/library_item.dart';
import '../../../core/models/media.dart';
import '../../../engine/screen_controls.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/providers.dart';
import '../media_player.dart';
import '../playback_session.dart';
import '../providers.dart';
import 'audio_view.dart';
import 'fullscreen_view.dart';
import 'player_controls.dart';
import 'player_shortcuts.dart';
import 'video_gestures.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

/// Shows what [PlaybackSession] plays; leaving it goes on in the mini-player.
class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final MediaPlayer _player;
  late final PlaybackSession _session;
  late final ScreenControls? _screen;
  final _videoKey = GlobalKey();

  LibraryItem? _item;
  bool _notFound = false;
  bool _fullscreen = false;

  @override
  void initState() {
    super.initState();
    _player = ref.read(mediaPlayerProvider);
    _session = ref.read(playbackSessionProvider.notifier);
    _screen = ref.read(screenControlsProvider);
    ref.listenManual(
      libraryProvider,
      (_, next) => _open(next.value),
      fireImmediately: true,
    );
  }

  void _open(List<LibraryItem>? items) {
    if (_item != null || items == null) return;
    final item = items.where((item) => item.id == widget.itemId).firstOrNull;
    setState(() {
      _item = item;
      _notFound = item == null;
    });
    // A provider must not change while the widgets are being built.
    if (item != null) {
      Future.microtask(() {
        if (mounted) _session.open(item);
      });
    }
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
    // A file that could not be played is not worth a mini-player.
    if (_player.playback.value.error != null) {
      Future.microtask(_session.close);
    }
    // The brightness was set for watching, not for the rest of the app.
    unawaited(_screen?.setBrightness(null));
    if (_fullscreen && defaultTargetPlatform == TargetPlatform.android) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([]);
    }
    super.dispose();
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
      actions: [
        if (_screen case final screen? when item.kind == MediaKind.video)
          IconButton(
            tooltip: l10n.pictureInPicture,
            icon: const Icon(FluentIcons.picture_in_picture_24_regular),
            onPressed: screen.enterPip,
          ),
      ],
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
                  child: VideoGestures(player: _player, child: picture),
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/media.dart';
import '../../engine/download_engine.dart';
import '../../engine/platform_actions.dart';
import '../settings/providers.dart';
import '../settings/ui/engine_error.dart';
import 'playback_session.dart';
import 'providers.dart';

/// Plays a finished download in the player chosen in the settings; pictures
/// open in the built-in viewer.
void openMedia(
  BuildContext context,
  WidgetRef ref, {
  required String id,
  required MediaKind kind,
  required String? path,
}) {
  final actions = ref.read(platformActionsProvider);
  if (kind == MediaKind.image || (path != null && isImagePath(path))) {
    context.push('/image/$id');
  } else if (path != null &&
      actions != null &&
      ref.read(externalPlayerProvider).contains(kind)) {
    // Two players must not be heard at once.
    ref.read(playbackSessionProvider.notifier).pause();
    openExternally(context, actions, path);
  } else {
    // Choosing the paused file again means playing it.
    final player = ref.read(playbackSessionProvider)?.id == id
        ? ref.read(mediaPlayerProvider)
        : null;
    if (player != null && !player.playback.value.playing) player.playOrPause();
    context.push('/player/$id');
  }
}

Future<void> openExternally(
  BuildContext context,
  PlatformActions actions,
  String path,
) async {
  try {
    await actions.openFile(path);
  } on EngineException catch (e) {
    if (!context.mounted) return;
    await showEngineError(context, e.message);
  }
}

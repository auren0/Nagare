import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/media.dart';
import '../../core/utils/file_name.dart';
import '../../engine/download_engine.dart';
import '../../engine/platform_actions.dart';
import '../settings/providers.dart';
import '../settings/ui/engine_error.dart';
import 'playback_session.dart';
import 'providers.dart';
import 'ui/risky_dialog.dart';

/// Plays a finished download in the player chosen in the settings; pictures
/// open in the built-in viewer, other files in another app. [format] is the
/// file's extension, which not every location shows.
void openMedia(
  BuildContext context,
  WidgetRef ref, {
  required String id,
  required MediaKind kind,
  required String? path,
  String? format,
}) {
  final actions = ref.read(platformActionsProvider);
  if (kind == MediaKind.file) {
    if (path != null && actions != null) {
      openExternally(context, actions, path, format: format);
    }
  } else if (kind == MediaKind.image || (path != null && isImagePath(path))) {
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

/// Programs and scripts are not opened: the user is shown where they are.
Future<void> openExternally(
  BuildContext context,
  PlatformActions actions,
  String path, {
  String? format,
}) async {
  try {
    if (isRiskyExtension(format ?? extensionOf(path))) {
      if (await askAboutRiskyFile(context)) await actions.showInFolder(path);
      return;
    }
    await actions.openFile(path);
  } on EngineException catch (e) {
    if (!context.mounted) return;
    await showEngineError(context, e.message);
  }
}

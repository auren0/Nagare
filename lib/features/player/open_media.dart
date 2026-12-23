import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/media.dart';
import '../../engine/download_engine.dart';
import '../../engine/platform_actions.dart';
import '../settings/providers.dart';

/// Plays a finished download in the player chosen in the settings.
void openMedia(
  BuildContext context,
  WidgetRef ref, {
  required String id,
  required MediaKind kind,
  required String? path,
}) {
  final actions = ref.read(platformActionsProvider);
  if (path != null &&
      actions != null &&
      ref.read(externalPlayerProvider).contains(kind)) {
    openExternally(context, actions, path);
  } else {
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
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(e.message)));
  }
}

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/filled_icon_style.dart';
import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/download.dart';
import '../../../core/models/media.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../../player/open_media.dart';
import 'error_overlay.dart';

/// Picture of a download card: the duration in a corner and, once the file is
/// there, a button that plays it.
class TaskPreview extends ConsumerWidget {
  const TaskPreview({super.key, required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = task.request;
    final path = task.path;
    final image =
        request.kind == MediaKind.image || (path != null && isImagePath(path));
    final file = request.kind == MediaKind.file;
    final l10n = AppLocalizations.of(context);
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Thumbnail(
            url: request.thumbnailUrl,
            kind: request.kind,
            path: path,
            format: request.fileExtension,
          ),
          if (task.status == TaskStatus.done)
            Center(
              child: IconButton.filled(
                tooltip: image
                    ? l10n.viewImage
                    : file
                    ? l10n.openFile
                    : l10n.play,
                iconSize: 32,
                style: filledIconStyle(context),
                icon: Icon(
                  image
                      ? FluentIcons.eye_32_filled
                      : file
                      ? FluentIcons.open_32_filled
                      : FluentIcons.play_32_filled,
                ),
                onPressed: () => openMedia(
                  context,
                  ref,
                  id: task.id,
                  kind: request.kind,
                  path: task.path,
                  format: request.fileExtension,
                ),
              ),
            ),
          if (request.duration case final duration? when task.error == null)
            Positioned(
              right: 8,
              bottom: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: Text(
                    formatDuration(duration),
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          if (task.error case final error?) ErrorOverlay(error),
          // Over the picture: it must not add to the height of the card.
          if (task.status != TaskStatus.done &&
              task.status != TaskStatus.failed)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LinearProgressIndicator(value: task.progress),
            ),
        ],
      ),
    );
  }
}

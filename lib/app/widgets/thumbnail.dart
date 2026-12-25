import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/media.dart';
import 'file_icon.dart';
import 'local_image.dart';

/// Remote preview with a placeholder for missing or expired pictures.
class Thumbnail extends ConsumerWidget {
  const Thumbnail({
    super.key,
    required this.url,
    required this.kind,
    this.path,
    this.format,
  });

  final String? url;
  final MediaKind kind;

  /// The extension of a file, to pick its icon.
  final String? format;

  /// The downloaded file; a picture is its own preview.
  final String? path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(switch (kind) {
          MediaKind.video => FluentIcons.movies_and_tv_24_regular,
          MediaKind.audio => FluentIcons.music_note_2_24_regular,
          MediaKind.image => FluentIcons.image_24_regular,
          MediaKind.file => fileIcon(format),
        }, color: colors.onSurfaceVariant),
      ),
    );
    if (path case final path? when isImagePath(path)) {
      return Image(
        image: ResizeImage(localImage(ref, path), width: 720),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    final url = this.url;
    if (url == null) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

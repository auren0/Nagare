import 'dart:io';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/media.dart';

/// Remote preview with a placeholder for missing or expired pictures.
class Thumbnail extends StatelessWidget {
  const Thumbnail({
    super.key,
    required this.url,
    required this.kind,
    this.path,
  });

  final String? url;
  final MediaKind kind;

  /// The downloaded file; a picture is its own preview.
  final String? path;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(switch (kind) {
          MediaKind.video => FluentIcons.movies_and_tv_24_regular,
          MediaKind.audio => FluentIcons.music_note_2_24_regular,
          MediaKind.image => FluentIcons.image_24_regular,
        }, color: colors.onSurfaceVariant),
      ),
    );
    if (path case final path? when isImagePath(path)) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        cacheWidth: 720,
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

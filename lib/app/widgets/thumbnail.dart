import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/media.dart';

/// Remote preview with a placeholder for missing or expired pictures.
class Thumbnail extends StatelessWidget {
  const Thumbnail({super.key, required this.url, required this.kind});

  final String? url;
  final MediaKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          kind == MediaKind.video
              ? FluentIcons.movies_and_tv_24_regular
              : FluentIcons.music_note_2_24_regular,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
    final url = this.url;
    if (url == null) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/source_logo.dart';
import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';

/// Audio/video chips, a divider, then one chip per site.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.kind,
    required this.source,
    required this.sources,
    this.images = false,
    required this.onKind,
    required this.onSource,
  });

  final MediaKind? kind;
  final String? source;
  final List<String> sources;

  /// The library has pictures, so they get a chip.
  final bool images;
  final ValueChanged<MediaKind?> onKind;
  final ValueChanged<String?> onSource;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget chip(
      String label,
      Widget avatar,
      bool selected,
      ValueChanged<bool> onSelected,
    ) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        avatar: avatar,
        label: Text(label),
        // The checkmark would cover the logo; the fill shows the choice.
        showCheckmark: false,
        selected: selected,
        onSelected: onSelected,
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
      child: Row(
        children: [
          for (final (value, label, icon) in [
            (MediaKind.audio, l10n.audio, FluentIcons.music_note_2_20_regular),
            (MediaKind.video, l10n.video, FluentIcons.video_20_regular),
            if (images)
              (MediaKind.image, l10n.images, FluentIcons.image_20_regular),
          ])
            chip(
              label,
              Icon(icon, size: 18),
              kind == value,
              (on) => onKind(on ? value : null),
            ),
          if (sources.isNotEmpty) ...[
            const SizedBox(height: 24, child: VerticalDivider(width: 12)),
            const SizedBox(width: 8),
            for (final name in sources)
              chip(
                name,
                SourceLogo(name),
                source == name,
                (on) => onSource(on ? name : null),
              ),
          ],
        ],
      ),
    );
  }
}

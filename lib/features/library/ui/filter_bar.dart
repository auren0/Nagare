import 'package:material_ui/material_ui.dart';

import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';

/// Audio/video chips, a divider, then one chip per site.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.kind,
    required this.source,
    required this.sources,
    required this.onKind,
    required this.onSource,
  });

  final MediaKind? kind;
  final String? source;
  final List<String> sources;
  final ValueChanged<MediaKind?> onKind;
  final ValueChanged<String?> onSource;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget chip(String label, bool selected, ValueChanged<bool> onSelected) =>
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilterChip(
            label: Text(label),
            selected: selected,
            onSelected: onSelected,
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
      child: Row(
        children: [
          for (final (value, label) in [
            (MediaKind.audio, l10n.audio),
            (MediaKind.video, l10n.video),
          ])
            chip(label, kind == value, (on) => onKind(on ? value : null)),
          if (sources.isNotEmpty) ...[
            const SizedBox(height: 24, child: VerticalDivider(width: 12)),
            const SizedBox(width: 8),
            for (final name in sources)
              chip(name, source == name, (on) => onSource(on ? name : null)),
          ],
        ],
      ),
    );
  }
}

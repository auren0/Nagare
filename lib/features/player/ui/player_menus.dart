import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/menu_item.dart';
import '../../../l10n/app_localizations.dart';
import '../media_player.dart';

const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

/// A sidecar file is titled with its whole name; the language says more.
String? _trackName(SubtitleOption option) {
  final title = option.title;
  final isFile =
      title != null &&
      const ['.vtt', '.srt', '.ass'].any(title.toLowerCase().endsWith);
  return isFile ? option.language : title ?? option.language;
}

String _speed(double rate) =>
    '${rate == rate.roundToDouble() ? rate.round() : rate}×';

class SpeedMenu extends StatelessWidget {
  const SpeedMenu({super.key, required this.rate, required this.onSelected});

  final double rate;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) => AppMenuButton<double>(
    tooltip: AppLocalizations.of(context).speed,
    icon: const Icon(FluentIcons.top_speed_24_regular),
    onSelected: onSelected,
    itemBuilder: (_) => [
      for (final speed in speeds)
        iconMenuItem(
          FluentIcons.top_speed_20_regular,
          _speed(speed),
          value: speed,
          selected: speed == rate,
        ),
    ],
  );
}

class SubtitleMenu extends StatelessWidget {
  const SubtitleMenu({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<SubtitleOption> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // An empty value stands for "off": a null one would not be reported.
    return AppMenuButton<String>(
      tooltip: l10n.subtitles,
      icon: const Icon(FluentIcons.subtitles_24_regular),
      onSelected: (id) => onSelected(id.isEmpty ? null : id),
      itemBuilder: (_) => [
        iconMenuItem(
          FluentIcons.dismiss_circle_20_regular,
          l10n.subtitlesOff,
          value: '',
          selected: selected == null,
        ),
        for (final (i, option) in options.indexed)
          iconMenuItem(
            FluentIcons.subtitles_20_regular,
            _trackName(option) ?? l10n.subtitleTrack(i + 1),
            value: option.id,
            selected: option.id == selected,
          ),
      ],
    );
  }
}

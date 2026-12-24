import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/section_label.dart';
import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';
import '../enqueue.dart';
import 'sheet_actions.dart';

/// Quality and subtitles of a probed link; also confirms playlists.
class CustomStep extends ConsumerStatefulWidget {
  const CustomStep({
    super.key,
    required this.result,
    required this.kind,
    this.height,
  });

  final ProbeResult result;
  final MediaKind kind;
  final int? height;

  @override
  ConsumerState<CustomStep> createState() => _CustomStepState();
}

class _CustomStepState extends ConsumerState<CustomStep> {
  late int? _height = widget.height;
  final _subtitles = <String>{};

  void _download() {
    enqueue(
      ref,
      widget.result,
      kind: widget.kind,
      maxHeight: _height,
      subtitles: _subtitles.toList(),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = widget.result;
    final video = widget.kind == MediaKind.video;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(result.title, style: Theme.of(context).textTheme.titleMedium),
        if (result case PlaylistInfo(:final entries))
          Text(l10n.playlistCount(entries.length)),
        if (video && result is MediaInfo) ...[
          SectionLabel(l10n.preferredQuality),
          Wrap(
            spacing: 8,
            children: [
              for (final height in result.heights)
                ChoiceChip(
                  label: Text('${height}p'),
                  selected: _height == height,
                  onSelected: (on) =>
                      setState(() => _height = on ? height : null),
                ),
            ],
          ),
          if (result.subtitles.isNotEmpty) ...[
            SectionLabel(l10n.subtitles),
            Wrap(
              spacing: 8,
              children: [
                for (final track in result.subtitles)
                  FilterChip(
                    label: Text(
                      track.auto ? l10n.autoSubtitle(track.name) : track.name,
                    ),
                    selected: _subtitles.contains(track.code),
                    onSelected: (on) => setState(
                      () => on
                          ? _subtitles.add(track.code)
                          : _subtitles.remove(track.code),
                    ),
                  ),
              ],
            ),
          ],
        ],
        SheetActions(confirmLabel: l10n.download, onConfirm: _download),
      ],
    );
  }
}

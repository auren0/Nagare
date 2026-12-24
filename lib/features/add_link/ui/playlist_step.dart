import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/tile_group.dart';
import '../../../core/models/media.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../enqueue.dart';
import 'sheet_actions.dart';

/// The entries of a playlist, to choose what to download.
class PlaylistStep extends ConsumerStatefulWidget {
  const PlaylistStep({
    super.key,
    required this.playlist,
    required this.kind,
    this.height,
  });

  final PlaylistInfo playlist;
  final MediaKind kind;
  final int? height;

  @override
  ConsumerState<PlaylistStep> createState() => _PlaylistStepState();
}

class _PlaylistStepState extends ConsumerState<PlaylistStep> {
  /// Indices into the entries; all of them at first.
  late final _chosen = {..._all};

  Iterable<int> get _all =>
      Iterable<int>.generate(widget.playlist.entries.length);

  void _download() {
    final playlist = widget.playlist;
    enqueue(
      ref,
      PlaylistInfo(
        url: playlist.url,
        title: playlist.title,
        entries: [
          for (final (i, entry) in playlist.entries.indexed)
            if (_chosen.contains(i)) entry,
        ],
      ),
      kind: widget.kind,
      maxHeight: widget.height,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final entries = widget.playlist.entries;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.playlist.title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.playlistSelected(_chosen.length, entries.length)),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              icon: const Icon(FluentIcons.select_all_on_20_regular),
              label: Text(l10n.selectAll),
              onPressed: () => setState(() => _chosen.addAll(_all)),
            ),
            TextButton.icon(
              icon: const Icon(FluentIcons.select_all_off_20_regular),
              label: Text(l10n.selectNone),
              onPressed: () => setState(_chosen.clear),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          // Long lists scroll inside, so the buttons stay in sight.
          height: min(
            entries.length * 66,
            MediaQuery.sizeOf(context).height * 0.45,
          ).toDouble(),
          child: ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final entry = entries[i];
              return GroupItem(
                first: i == 0,
                last: i == entries.length - 1,
                child: CheckboxListTile(
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _chosen.contains(i),
                  onChanged: (on) =>
                      setState(() => on! ? _chosen.add(i) : _chosen.remove(i)),
                  title: Text(
                    '${i + 1}. ${entry.title}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  secondary: switch (entry.duration) {
                    final duration? => Text(formatDuration(duration)),
                    null => null,
                  },
                ),
              );
            },
          ),
        ),
        SheetActions(
          confirmLabel: l10n.downloadCount(_chosen.length),
          onConfirm: _chosen.isEmpty ? null : _download,
        ),
      ],
    );
  }
}

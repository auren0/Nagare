import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/download.dart';
import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';
import '../../queue/providers.dart';

/// Video/audio, quality and subtitle choice for a probed link.
class DownloadOptions extends ConsumerStatefulWidget {
  const DownloadOptions({super.key, required this.result});

  final ProbeResult result;

  @override
  ConsumerState<DownloadOptions> createState() => _DownloadOptionsState();
}

class _DownloadOptionsState extends ConsumerState<DownloadOptions> {
  var _kind = MediaKind.video;
  int? _height;
  final _subtitles = <String>{};

  void _download() {
    final result = widget.result;
    final targets = switch (result) {
      MediaInfo() => [(url: result.url, title: result.title)],
      PlaylistInfo(:final entries) => [
        for (final e in entries) (url: e.url, title: e.title),
      ],
    };
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final video = _kind == MediaKind.video;
    for (final (i, target) in targets.indexed) {
      ref
          .read(queueProvider.notifier)
          .add(
            DownloadRequest(
              id: '$stamp-$i',
              url: target.url,
              title: target.title,
              kind: _kind,
              maxHeight: video ? _height : null,
              subtitles: video ? _subtitles.toList() : const [],
            ),
          );
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = widget.result;
    final video = _kind == MediaKind.video;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(result.title, style: Theme.of(context).textTheme.titleMedium),
        if (result case PlaylistInfo(:final entries))
          Text(l10n.playlistCount(entries.length)),
        const SizedBox(height: 12),
        SegmentedButton<MediaKind>(
          segments: [
            ButtonSegment(value: MediaKind.video, label: Text(l10n.video)),
            ButtonSegment(value: MediaKind.audio, label: Text(l10n.audio)),
          ],
          selected: {_kind},
          selectedIcon: const Icon(FluentIcons.checkmark_24_regular),
          onSelectionChanged: (s) => setState(() => _kind = s.first),
        ),
        if (video && result is MediaInfo) ...[
          const SizedBox(height: 12),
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
            const SizedBox(height: 12),
            Text(l10n.subtitles),
            Wrap(
              spacing: 8,
              children: [
                for (final track in result.subtitles)
                  FilterChip(
                    label: Text(track.name),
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
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(FluentIcons.arrow_download_24_regular),
            label: Text(l10n.download),
            onPressed: _download,
          ),
        ),
      ],
    );
  }
}

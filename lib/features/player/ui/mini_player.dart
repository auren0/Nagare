import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/media_text.dart';
import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/library_item.dart';
import '../../../core/models/media.dart';
import '../../../l10n/app_localizations.dart';
import '../media_player.dart';
import '../playback_session.dart';
import '../providers.dart';

/// The open file as a bar under the other screens; a tap opens the player.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key, required this.item});

  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final player = ref.watch(mediaPlayerProvider);
    // Built once: the position must not rebuild the picture.
    final picture = item.kind == MediaKind.video
        ? player.videoView(subtitles: false)
        : Thumbnail(url: item.thumbnailUrl, kind: item.kind);
    return ValueListenableBuilder<Playback>(
      valueListenable: player.playback,
      child: picture,
      builder: (context, playback, picture) => Card.filled(
        margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        clipBehavior: Clip.antiAlias,
        color: theme.colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () => context.push('/player/${item.id}'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                minHeight: 2,
                value: playback.duration == Duration.zero
                    ? 0
                    : (playback.position.inMilliseconds /
                              playback.duration.inMilliseconds)
                          .clamp(0.0, 1.0),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(width: 88, height: 50, child: picture),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          if (item.uploader ?? item.source case final by?) ...[
                            const SizedBox(height: lineGap),
                            Text(
                              by,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: playback.playing ? l10n.pause : l10n.play,
                      icon: Icon(
                        playback.playing
                            ? FluentIcons.pause_24_filled
                            : FluentIcons.play_24_filled,
                      ),
                      onPressed: player.playOrPause,
                    ),
                    IconButton(
                      tooltip: l10n.stopPlayback,
                      icon: const Icon(FluentIcons.dismiss_24_regular),
                      onPressed: () =>
                          ref.read(playbackSessionProvider.notifier).close(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

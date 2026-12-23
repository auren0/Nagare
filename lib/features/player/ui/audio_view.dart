import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/library_item.dart';
import '../media_player.dart';
import 'player_controls.dart';

/// Cover art, title and controls.
class AudioView extends StatelessWidget {
  const AudioView({super.key, required this.item, required this.player});

  final LibraryItem item;
  final MediaPlayer player;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Thumbnail(
                          url: item.thumbnailUrl,
                          kind: item.kind,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              if (item.uploader case final uploader?)
                Text(
                  uploader,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 12),
              ExcludeFocus(child: PlayerControls(player: player)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

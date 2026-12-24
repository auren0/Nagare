import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/item_transitions.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../core/models/download.dart';
import '../../queue/providers.dart';
import '../../queue/ui/playlist_row.dart';

/// What is not downloaded yet, above the files of Downloads.
class ActiveDownloads extends ConsumerWidget {
  const ActiveDownloads({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = [
      for (final task in ref.watch(queueProvider))
        if (task.status != TaskStatus.done) task,
    ];
    return AnimatedItems(
      items: tasks,
      id: (task) => task.id,
      builder: (context, entries, list) => entries.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: [
                  for (final entry in entries)
                    list.row(
                      entry,
                      GroupItem(
                        first: entry.id == tasks.firstOrNull?.id,
                        last: entry.id == tasks.lastOrNull?.id,
                        child: PlaylistRow(task: entry.item),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

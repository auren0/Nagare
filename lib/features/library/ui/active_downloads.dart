import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    if (tasks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        children: [
          for (final (i, task) in tasks.indexed)
            GroupItem(
              key: ValueKey(task.id),
              first: i == 0,
              last: i == tasks.length - 1,
              child: PlaylistRow(task: task),
            ),
        ],
      ),
    );
  }
}

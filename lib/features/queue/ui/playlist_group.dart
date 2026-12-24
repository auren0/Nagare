import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/collapsible.dart';
import '../../../app/widgets/item_transitions.dart';
import '../../../app/widgets/media_text.dart';
import '../../../app/widgets/menu_item.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../core/models/download.dart';
import '../../../core/utils/format.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/ui/delete_dialog.dart';
import '../providers.dart';
import 'playlist_row.dart';

/// The downloads of one playlist: a summary, then one row each.
class PlaylistGroup extends ConsumerStatefulWidget {
  const PlaylistGroup({super.key, required this.tasks});

  /// In the order of the playlist, not empty.
  final List<DownloadTask> tasks;

  @override
  ConsumerState<PlaylistGroup> createState() => _PlaylistGroupState();
}

class _PlaylistGroupState extends ConsumerState<PlaylistGroup> {
  var _open = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tasks = widget.tasks;
    int count(TaskStatus status) =>
        tasks.where((task) => task.status == status).length;
    final done = count(TaskStatus.done);
    final failed = count(TaskStatus.failed);
    final progress =
        tasks.fold(0.0, (sum, task) => sum + task.progress) / tasks.length;
    final left = ref
        .read(queueProvider.notifier)
        .playlistEta(tasks.first.request.playlistId!);
    final summary = [
      l10n.playlistDone(done, tasks.length),
      if (failed > 0) l10n.playlistFailed(failed),
      if (left != null) formatEta(l10n, left),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          GroupItem(
            first: true,
            last: !_open,
            child: ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              leading: const TileIcon(FluentIcons.apps_list_24_regular),
              title: Text(
                tasks.first.request.playlistTitle ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: lineGap),
                  Text(summary),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: progress,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _open
                        ? FluentIcons.chevron_up_20_regular
                        : FluentIcons.chevron_down_20_regular,
                    semanticLabel: _open ? l10n.hideItems : l10n.showItems,
                  ),
                  _menu(l10n),
                ],
              ),
              onTap: () => setState(() => _open = !_open),
            ),
          ),
          Collapsible(
            open: _open,
            child: AnimatedItems(
              items: tasks,
              id: (task) => task.id,
              builder: (context, entries, list) => Column(
                children: [
                  for (final entry in entries)
                    list.row(
                      entry,
                      GroupItem(
                        first: false,
                        last: entry.id == tasks.last.id,
                        child: PlaylistRow(task: entry.item),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menu(AppLocalizations l10n) {
    final tasks = widget.tasks;
    final queue = ref.read(queueProvider.notifier);
    final ids = {for (final task in tasks) task.id};
    final stopped = [
      for (final task in tasks)
        if (task.status == TaskStatus.paused ||
            task.status == TaskStatus.failed)
          task.id,
    ];
    final done = [
      for (final task in tasks)
        if (task.status == TaskStatus.done) task.id,
    ];
    return AppMenuButton<void>(
      tooltip: l10n.more,
      icon: const Icon(FluentIcons.more_vertical_20_regular),
      itemBuilder: (_) => [
        if (tasks.any((task) => task.isActive))
          iconMenuItem(
            FluentIcons.pause_20_regular,
            l10n.pauseAll,
            onTap: () => queue.pauseMany(ids),
          ),
        if (stopped.isNotEmpty)
          iconMenuItem(
            FluentIcons.play_20_regular,
            l10n.resumeAll,
            onTap: () => stopped.forEach(queue.resume),
          ),
        // The files stay in Downloads; only the rows go.
        if (done.isNotEmpty)
          iconMenuItem(
            FluentIcons.eye_off_20_regular,
            l10n.hideCard,
            onTap: () => done.forEach(queue.remove),
          ),
        iconMenuItem(
          FluentIcons.delete_20_regular,
          l10n.delete,
          onTap: () => confirmDelete(context, ref, ids),
        ),
      ],
    );
  }
}

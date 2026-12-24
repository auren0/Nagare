import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/item_transitions.dart';
import '../../../app/widgets/slot_grid.dart';
import '../../../core/models/download.dart';
import 'task_card.dart';

/// Download cards in one or two columns, never wider than [_maxCard].
class TaskGrid extends StatelessWidget {
  const TaskGrid({super.key, required this.tasks});

  static const _maxCard = 420.0;
  static const _minColumn = 280.0;
  static const _gap = 12.0;

  final List<DownloadTask> tasks;

  @override
  Widget build(BuildContext context) => AnimatedItems(
    items: tasks,
    id: (task) => task.id,
    builder: (context, entries, list) {
      // Built once here; a frame of the animation only moves them.
      final cards = [
        for (final entry in entries)
          list.track(
            entry,
            FadeTransition(
              opacity: entry.presence,
              child: ScaleTransition(
                scale: entry.presence.drive(Tween(begin: 0.85, end: 1)),
                child: TaskCard(task: entry.item),
              ),
            ),
          ),
      ];
      return AnimatedBuilder(
        animation: Listenable.merge([
          for (final entry in entries) entry.presence,
        ]),
        builder: (context, _) => SlotGrid(
          presence: [for (final entry in entries) entry.presence.value],
          minColumn: _minColumn,
          maxWidth: _maxCard,
          gap: _gap,
          children: cards,
        ),
      );
    },
  );
}

import 'package:material_ui/material_ui.dart';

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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.maxWidth;
      final two = available >= _minColumn * 2 + _gap;
      final width = two
          ? (available - _gap) / 2
          : available.clamp(0.0, _maxCard);
      return Wrap(
        alignment: two ? WrapAlignment.start : WrapAlignment.center,
        spacing: _gap,
        children: [
          for (final task in tasks)
            SizedBox(
              key: ValueKey(task.id),
              width: width,
              child: TaskCard(task: task),
            ),
        ],
      );
    },
  );
}

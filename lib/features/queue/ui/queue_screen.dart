import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'task_tile.dart';

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(queueProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navQueue)),
      body: tasks.isEmpty
          ? Center(child: Text(l10n.queueEmpty))
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, i) =>
                  TaskTile(key: ValueKey(tasks[i].id), task: tasks[i]),
            ),
    );
  }
}

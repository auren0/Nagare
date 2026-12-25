import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/menu_item.dart';
import '../../../core/models/download.dart';
import '../../../core/utils/file_name.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/library_repository.dart';
import '../../library/ui/delete_dialog.dart';
import '../../player/open_media.dart';
import '../providers.dart';

/// The menu of a home card.
class TaskMenu extends ConsumerWidget {
  const TaskMenu({super.key, required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.watch(platformActionsProvider);
    final done = task.status == TaskStatus.done;
    final path = task.path;
    final risky = isRiskyExtension(task.request.fileExtension);

    // One link can give several files (pictures): "id", "id.2" and so on.
    Future<void> delete() async {
      final items = await ref.read(libraryRepositoryProvider).all();
      if (!context.mounted) return;
      await confirmDelete(
        context,
        ref,
        {
          task.id,
          for (final item in items)
            if (item.id.startsWith('${task.id}.')) item.id,
        },
        title: task.request.title,
        unfinished: !done,
      );
    }

    return AppMenuButton<void>(
      tooltip: l10n.more,
      icon: const Icon(FluentIcons.more_vertical_20_regular),
      itemBuilder: (_) => [
        if (done && actions != null && path != null)
          iconMenuItem(
            // A program is never run from here, and the menu says why.
            risky
                ? FluentIcons.warning_20_regular
                : FluentIcons.open_20_regular,
            risky ? l10n.riskyMenu : l10n.openFile,
            onTap: () => openExternally(
              context,
              actions,
              path,
              format: task.request.fileExtension,
            ),
          ),
        // The file stays in Downloads; only the card goes.
        if (done)
          iconMenuItem(
            FluentIcons.eye_off_20_regular,
            l10n.hideCard,
            onTap: () => ref.read(queueProvider.notifier).remove(task.id),
          ),
        iconMenuItem(FluentIcons.delete_20_regular, l10n.delete, onTap: delete),
      ],
    );
  }
}

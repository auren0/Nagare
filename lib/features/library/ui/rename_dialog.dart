import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_dialog.dart';
import '../../../core/models/library_item.dart';
import '../../../data/library_repository.dart';
import '../../../l10n/app_localizations.dart';

/// Changes the title shown in the app; the file keeps its name.
Future<void> renameItem(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item,
) async {
  final repository = ref.read(libraryRepositoryProvider);
  final title = await showAppDialog<String>(
    context: context,
    builder: (_) => _RenameDialog(item.title),
  );
  final trimmed = title?.trim() ?? '';
  if (trimmed.isEmpty || trimmed == item.title) return;
  await repository.add(item.renamedTo(trimmed));
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog(this.title);

  final String title;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.title)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.title.length,
    );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      icon: const Icon(FluentIcons.rename_24_regular),
      title: Text(l10n.rename),
      content: SizedBox(
        width: 400,
        child: TextField(
          controller: _controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _confirm(),
          decoration: InputDecoration(labelText: l10n.titleLabel),
        ),
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(FluentIcons.dismiss_20_regular),
          label: Text(l10n.cancel),
          onPressed: () => Navigator.of(context).pop(),
        ),
        TextButton.icon(
          icon: const Icon(FluentIcons.checkmark_20_regular),
          label: Text(l10n.rename),
          onPressed: _confirm,
        ),
      ],
    );
  }
}

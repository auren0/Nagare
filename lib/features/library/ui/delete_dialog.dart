import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_dialog.dart';
import '../../../app/motion.dart';
import '../../../app/widgets/toast.dart';
import '../../../l10n/app_localizations.dart';
import '../remover.dart';

/// Asks what to do, then removes [ids]. [unfinished] is a download without a
/// file yet, so there is nothing to keep. False if cancelled.
Future<bool> confirmDelete(
  BuildContext context,
  WidgetRef ref,
  Set<String> ids, {
  String? title,
  bool unfinished = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final remover = ref.read(downloadRemoverProvider);
  final files = await showAppDialog<bool>(
    context: context,
    builder: (context) {
      Widget choice(bool value, IconData icon, String label, String about) =>
          _Choice(value: value, icon: icon, label: label, about: about);
      return AlertDialog(
        title: Text(
          ids.length == 1 ? l10n.deleteOneTitle : l10n.deleteTitle(ids.length),
        ),
        contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (unfinished)
                  choice(
                    true,
                    FluentIcons.delete_24_regular,
                    l10n.deleteUnfinished,
                    l10n.deleteUnfinishedDesc,
                  )
                else ...[
                  choice(
                    false,
                    FluentIcons.dismiss_circle_24_regular,
                    l10n.removeFromList,
                    l10n.removeFromListDesc,
                  ),
                  choice(
                    true,
                    FluentIcons.delete_24_regular,
                    l10n.deleteFile,
                    defaultTargetPlatform == TargetPlatform.windows
                        ? l10n.deleteFileRecycle
                        : l10n.deleteFileDesc,
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      );
    },
  );
  if (files == null) return false;
  final failed = await remover.remove(ids, files: files);
  if (failed > 0) {
    showToast(
      messenger,
      l10n.deleteFailed(failed),
      icon: FluentIcons.error_circle_24_regular,
    );
  }
  return true;
}

/// An option of the dialog; it lights up for a moment before the dialog goes.
class _Choice extends StatefulWidget {
  const _Choice({
    required this.value,
    required this.icon,
    required this.label,
    required this.about,
  });

  final bool value;
  final IconData icon;
  final String label;
  final String about;

  @override
  State<_Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<_Choice> {
  var _taken = false;

  Future<void> _take() async {
    final route = ModalRoute.of(context)!;
    final wait = motion(context, 130);
    if (_taken) return;
    setState(() => _taken = true);
    if (wait != Duration.zero) await Future<void>.delayed(wait);
    // The other option, Cancel or a tap outside may have closed it.
    if (mounted && route.isCurrent) Navigator.of(context).pop(widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondaryContainer;
    return TweenAnimationBuilder(
      tween: ColorTween(end: color.withValues(alpha: _taken ? 1 : 0)),
      duration: motion(context, 160),
      builder: (context, color, _) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        tileColor: color,
        leading: Icon(widget.icon),
        title: Text(widget.label),
        subtitle: Text(widget.about),
        onTap: _take,
      ),
    );
  }
}

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'add_link_sheet.dart';

class AddLinkBar extends StatelessWidget {
  const AddLinkBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.tonalIcon(
          icon: const Icon(FluentIcons.link_add_24_regular),
          label: Text(l10n.addLinkHint),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final added = await showModalBottomSheet<bool>(
              context: context,
              useRootNavigator: true,
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              builder: (_) => const AddLinkSheet(),
            );
            if (added ?? false) {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.addedToQueue)),
              );
            }
          },
        ),
      ),
    );
  }
}

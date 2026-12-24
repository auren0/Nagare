import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/tile_group.dart';
import '../../../l10n/app_localizations.dart';
import '../remover.dart';

/// Says how many files are gone and removes their entries in one tap.
class MissingBanner extends ConsumerWidget {
  const MissingBanner({super.key, required this.ids});

  final Set<String> ids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return TileGroup(
      children: [
        ListTile(
          leading: Icon(
            FluentIcons.warning_24_regular,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(l10n.missingCount(ids.length)),
          trailing: TextButton.icon(
            icon: const Icon(FluentIcons.broom_20_regular),
            label: Text(l10n.cleanUp),
            // Only the entries: there is nothing left to delete.
            onPressed: () =>
                ref.read(downloadRemoverProvider).remove(ids, files: false),
          ),
        ),
      ],
    );
  }
}

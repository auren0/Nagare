import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../l10n/app_localizations.dart';

/// Says how many files are gone and removes their entries in one tap.
class MissingBanner extends StatelessWidget {
  const MissingBanner({
    super.key,
    required this.count,
    required this.onCleanUp,
  });

  final int count;
  final VoidCallback onCleanUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TileGroup(
      children: [
        ListTile(
          leading: Icon(
            FluentIcons.warning_24_regular,
            color: Theme.of(context).colorScheme.error,
          ),
          title: AnimatedSwitcher(
            duration: motion(context),
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [...previous, ?current],
            ),
            child: Text(l10n.missingCount(count), key: ValueKey(count)),
          ),
          trailing: TextButton.icon(
            icon: const Icon(FluentIcons.broom_20_regular),
            label: Text(l10n.cleanUp),
            onPressed: onCleanUp,
          ),
        ),
      ],
    );
  }
}

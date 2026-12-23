import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/tile_group.dart';

/// One option of a single choice; the selected one has a checkmark.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    leading: TileIcon(icon),
    title: Text(label),
    selected: selected,
    trailing: selected ? const Icon(FluentIcons.checkmark_24_regular) : null,
    onTap: onTap,
  );
}

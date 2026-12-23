import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/tile_group.dart';

/// Icon, title, one line of description and, on the right, a value or widget.
class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  /// A tile that leads to another page.
  const SettingTile.link({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    required this.onTap,
  }) : trailing = const Icon(FluentIcons.chevron_right_24_regular),
       enabled = true;

  final IconData icon;
  final String title;
  final String? description;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    enabled: enabled,
    leading: TileIcon(icon),
    title: Text(title),
    subtitle: switch (description) {
      final text? => Text(text),
      null => null,
    },
    trailing: trailing,
    onTap: onTap,
  );
}

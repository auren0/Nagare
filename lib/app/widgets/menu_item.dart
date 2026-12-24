import 'package:material_ui/material_ui.dart';

/// A menu entry with its icon.
PopupMenuItem<T> iconMenuItem<T>(
  IconData icon,
  String label, {
  T? value,
  VoidCallback? onTap,
}) => PopupMenuItem<T>(
  value: value,
  onTap: onTap,
  child: Row(
    children: [
      Icon(icon),
      const SizedBox(width: 12),
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
    ],
  ),
);

import 'package:material_ui/material_ui.dart';

import 'section_label.dart';

const _outer = Radius.circular(20);
const _inner = Radius.circular(6);

/// One tile of a group: the group's own corners are large, the ones between
/// tiles small.
class GroupItem extends StatelessWidget {
  const GroupItem({
    super.key,
    required this.child,
    required this.first,
    required this.last,
  });

  final Widget child;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: first ? _outer : _inner,
        bottom: last ? _outer : _inner,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 2),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        // The ink of a tile must have the same corners as the tile.
        child: ListTileTheme.merge(shape: shape, child: child),
      ),
    );
  }
}

/// A short list of tiles with an optional section header.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, this.label, required this.children});

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, label == null ? 8 : 0, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label case final label?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SectionLabel(label),
          ),
        for (final (i, child) in children.indexed)
          GroupItem(
            first: i == 0,
            last: i == children.length - 1,
            child: child,
          ),
      ],
    ),
  );
}

/// Leading icon of a tile on a tinted square.
class TileIcon extends StatelessWidget {
  const TileIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: colors.onSecondaryContainer),
    );
  }
}

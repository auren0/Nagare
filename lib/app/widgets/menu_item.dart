import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../motion.dart';

/// A menu entry with its icon.
class AppMenuItem<T> {
  const AppMenuItem(
    this.icon,
    this.label, {
    this.value,
    this.onTap,
    this.selected,
  });

  final IconData icon;
  final String label;
  final T? value;
  final VoidCallback? onTap;

  /// Null in a menu of actions; otherwise whether this is the choice in force.
  final bool? selected;
}

AppMenuItem<T> iconMenuItem<T>(
  IconData icon,
  String label, {
  T? value,
  VoidCallback? onTap,
  bool? selected,
}) => AppMenuItem<T>(
  icon,
  label,
  value: value,
  onTap: onTap,
  selected: selected,
);

/// An icon button with a menu that grows out of it.
class AppMenuButton<T> extends StatelessWidget {
  const AppMenuButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.itemBuilder,
    this.onSelected,
  });

  final String tooltip;
  final Widget icon;
  final List<AppMenuItem<T>> Function(BuildContext context) itemBuilder;
  final ValueChanged<T>? onSelected;

  Future<void> _open(BuildContext context) async {
    final navigator = Navigator.of(context);
    final button = context.findRenderObject()! as RenderBox;
    final anchor =
        button.localToGlobal(
          Offset.zero,
          ancestor: navigator.overlay!.context.findRenderObject(),
        ) &
        button.size;
    final chosen = await navigator.push(
      _MenuRoute<T>(
        anchor: anchor,
        items: itemBuilder(context),
        themes: InheritedTheme.capture(from: context, to: navigator.context),
        duration: motion(context, 180),
        label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      ),
    );
    if (chosen == null) return;
    chosen.onTap?.call();
    if (chosen.value case final value? when context.mounted) {
      onSelected?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) => IconButton(
      tooltip: tooltip,
      icon: icon,
      onPressed: () => _open(context),
    ),
  );
}

class _MenuRoute<T> extends PopupRoute<AppMenuItem<T>> {
  _MenuRoute({
    required this.anchor,
    required this.items,
    required this.themes,
    required this.duration,
    required this.label,
  });

  final Rect anchor;
  final List<AppMenuItem<T>> items;
  final CapturedThemes themes;
  final Duration duration;
  final String label;

  @override
  Duration get transitionDuration => duration;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => label;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final size = MediaQuery.sizeOf(context);
    // The corner at the button is the one it grows from.
    final left = anchor.center.dx < size.width / 2;
    final up = anchor.center.dy > size.height / 2;
    final curve = CurveTween(curve: Curves.easeOutCubic);
    return CustomSingleChildLayout(
      delegate: _Place(anchor, left, up, MediaQuery.paddingOf(context)),
      child: FadeTransition(
        opacity: animation.drive(curve),
        child: ScaleTransition(
          scale: animation.drive(curve).drive(Tween(begin: 0.9, end: 1)),
          alignment: Alignment(left ? -1 : 1, up ? 1 : -1),
          child: themes.wrap(_Menu<T>(items: items)),
        ),
      ),
    );
  }
}

class _Place extends SingleChildLayoutDelegate {
  _Place(this.anchor, this.left, this.up, this.padding);

  final Rect anchor;
  final bool left;
  final bool up;
  final EdgeInsets padding;

  static const _margin = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        padding
            .add(const EdgeInsets.all(_margin))
            .deflateSize(constraints.biggest),
      );

  @override
  Offset getPositionForChild(Size size, Size child) {
    double within(double value, double min, double max) =>
        value.clamp(min, max < min ? min : max);
    return Offset(
      within(
        left ? anchor.left : anchor.right - child.width,
        padding.left + _margin,
        size.width - padding.right - _margin - child.width,
      ),
      within(
        up ? anchor.bottom - child.height : anchor.top,
        padding.top + _margin,
        size.height - padding.bottom - _margin - child.height,
      ),
    );
  }

  @override
  bool shouldRelayout(_Place old) =>
      anchor != old.anchor || padding != old.padding;
}

class _Menu<T> extends StatefulWidget {
  const _Menu({required this.items});

  final List<AppMenuItem<T>> items;

  @override
  State<_Menu<T>> createState() => _MenuState<T>();
}

class _MenuState<T> extends State<_Menu<T>> {
  AppMenuItem<T>? _pressed;

  /// Shows what was taken for a moment, then closes.
  Future<void> _choose(AppMenuItem<T> item) async {
    if (_pressed != null) return;
    final route = ModalRoute.of(context)!;
    final wait = motion(context, 120);
    setState(() => _pressed = item);
    if (wait != Duration.zero) await Future<void>.delayed(wait);
    // Not if it was dismissed meanwhile.
    if (mounted && route.isCurrent) Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final choice = widget.items.any((item) => item.selected != null);
    return Material(
      color: theme.popupMenuTheme.color ?? colors.surfaceContainer,
      elevation: 3,
      shape:
          theme.popupMenuTheme.shape ??
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 160, maxWidth: 300),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in widget.items)
                  _entry(context, item, choice),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _entry(BuildContext context, AppMenuItem<T> item, bool choice) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // While closing, the highlight has already moved to the new choice.
    final lit = _pressed == null
        ? item.selected ?? false
        : identical(_pressed, item);
    final duration = motion(context, 150);
    return Semantics(
      button: true,
      selected: item.selected,
      child: TweenAnimationBuilder(
        tween: Tween<double>(end: lit ? 1 : 0),
        duration: duration,
        builder: (context, value, child) => Material(
          color: colors.secondaryContainer.withValues(alpha: max(0, value)),
          borderRadius: BorderRadius.circular(10),
          child: child,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          hoverDuration: duration,
          onTap: () => _choose(item),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(item.icon),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  if (choice) ...[
                    const SizedBox(width: 12),
                    AnimatedOpacity(
                      opacity: lit ? 1 : 0,
                      duration: duration,
                      child: const Icon(
                        FluentIcons.checkmark_20_regular,
                        size: 20,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

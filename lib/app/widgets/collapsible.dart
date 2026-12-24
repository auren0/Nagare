import 'package:material_ui/material_ui.dart';

import '../motion.dart';

/// [child] folds away and back instead of jumping.
class Collapsible extends StatelessWidget {
  const Collapsible({super.key, required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = motion(context);
    return TweenAnimationBuilder(
      tween: Tween<double>(end: open ? 1 : 0),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (context, value, _) => value == 0
          ? const SizedBox(width: double.infinity)
          : ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: value,
                child: IgnorePointer(
                  ignoring: !open,
                  child: Opacity(opacity: value, child: child),
                ),
              ),
            ),
    );
  }
}

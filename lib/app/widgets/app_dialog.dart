import 'package:material_ui/material_ui.dart';

import '../motion.dart';

/// [showDialog] that fades in while growing a little, and leaves the same way.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black54,
  transitionDuration: motion(context, 180),
  pageBuilder: (context, _, _) => builder(context),
  transitionBuilder: (context, animation, _, child) {
    final curve = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: curve.drive(Tween(begin: 0.92, end: 1)),
        child: child,
      ),
    );
  },
);

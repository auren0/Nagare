import 'package:material_ui/material_ui.dart';

/// Room for exactly [lines] lines of [style], whatever [child] holds: nothing,
/// one short line or glyphs from a taller fallback font. Keeps cards equal.
class FixedLines extends StatelessWidget {
  const FixedLines({
    super.key,
    this.lines = 1,
    required this.style,
    this.child,
  });

  final int lines;
  final TextStyle? style;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: SizedBox(
          width: double.infinity,
          child: Text('${'\n' * (lines - 1)} ', style: style),
        ),
      ),
      if (child case final child?) Positioned.fill(child: child),
    ],
  );
}

import 'package:material_ui/material_ui.dart';

/// The app name over a large, faint 流 ("flow", the meaning of Nagare).
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    return SizedBox(
      height: 140,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: ExcludeSemantics(
              child: Text(
                '流',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'ShipporiMincho',
                  fontWeight: FontWeight.w600,
                  fontSize: 128,
                  height: 1,
                  color: theme.colorScheme.primary.withValues(
                    alpha: light ? 0.13 : 0.18,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Nagare', style: theme.textTheme.displaySmall),
          ),
        ],
      ),
    );
  }
}

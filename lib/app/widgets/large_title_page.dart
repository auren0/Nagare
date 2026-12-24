import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Widest a page's content gets; the rest stays empty at the sides.
const maxContentWidth = 720.0;

/// Page with a back button and a large title that collapses on scroll.
class LargeTitlePage extends StatelessWidget {
  const LargeTitlePage({
    super.key,
    required this.title,
    required this.slivers,
    this.bigTitle = false,
    this.leading,
    this.actions,
    this.controller,
    this.titleWidget,
  });

  final ScrollController? controller;

  final Widget? leading;
  final List<Widget>? actions;

  final String title;

  /// Shown instead of a plain [title], for one that changes with a transition.
  final Widget? titleWidget;
  final List<Widget> slivers;

  /// The settings root uses a bigger, taller title.
  final bool bigTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget appBar = SliverAppBar.large(
      title: titleWidget ?? Text(title),
      leading: leading,
      actions: actions,
      expandedHeight: bigTitle ? 176 : null,
    );
    if (bigTitle) {
      appBar = Theme(
        data: theme.copyWith(
          textTheme: theme.textTheme.copyWith(
            headlineMedium: theme.textTheme.displaySmall,
          ),
        ),
        child: appBar,
      );
    }
    final side = math.max(
      0.0,
      (MediaQuery.sizeOf(context).width - maxContentWidth) / 2,
    );
    return Scaffold(
      body: CustomScrollView(
        controller: controller,
        slivers: [
          appBar,
          for (final sliver in slivers)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: side),
              sliver: sliver,
            ),
          SliverPadding(
            padding: EdgeInsets.only(
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Page with a back button and a large title that collapses on scroll.
class LargeTitlePage extends StatelessWidget {
  const LargeTitlePage({
    super.key,
    required this.title,
    required this.slivers,
    this.bigTitle = false,
  });

  final String title;
  final List<Widget> slivers;

  /// The settings root uses a bigger, taller title.
  final bool bigTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget appBar = SliverAppBar.large(
      title: Text(title),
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
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          appBar,
          ...slivers,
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

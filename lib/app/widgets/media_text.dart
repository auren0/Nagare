import 'package:material_ui/material_ui.dart';

import 'fixed_lines.dart';

/// The room between the lines of a title, its author and its source.
const lineGap = 4.0;

/// Title, author and source of a file in a block of one height: the title at
/// the top, the other two anchored at the bottom. A short title leaves its
/// spare line between them, not a hole under the author.
class MediaText extends StatelessWidget {
  const MediaText({
    super.key,
    required this.title,
    this.author,
    required this.source,
    this.sourceStyle,
  });

  final String title;

  /// Null or empty: the source moves to the bottom alone.
  final Widget? author;
  final Widget source;

  /// The style of the two lower lines.
  final TextStyle? sourceStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleSmall;
    final muted = sourceStyle;
    return Stack(
      children: [
        // What the block holds when every line is full.
        Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Column(
            children: [
              FixedLines(lines: 2, style: titleStyle),
              const SizedBox(height: lineGap),
              FixedLines(style: muted),
              const SizedBox(height: lineGap),
              FixedLines(style: muted),
            ],
          ),
        ),
        Positioned.fill(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
              const Spacer(),
              if (author case final author?) ...[
                FixedLines(style: muted, child: author),
                const SizedBox(height: lineGap),
              ],
              FixedLines(style: muted, child: source),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/utils/format.dart';

class SeekBar extends StatefulWidget {
  const SeekBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onScrub,
    required this.onSeek,
  });

  final Duration position;
  final Duration duration;

  /// Called while the finger is down, for a rough picture of the place.
  final ValueChanged<Duration> onScrub;

  /// Called when it is lifted.
  final ValueChanged<Duration> onSeek;

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  /// Milliseconds under the finger while dragging.
  double? _drag;
  final _sinceScrub = Stopwatch()..start();
  bool _fresh = true;

  void _move(double value) {
    setState(() => _drag = value);
    // Every pixel of a drag would be more jumps than a player can follow.
    if (!_fresh && _sinceScrub.elapsedMilliseconds < 80) return;
    _fresh = false;
    _sinceScrub.reset();
    widget.onScrub(Duration(milliseconds: value.round()));
  }

  @override
  Widget build(BuildContext context) {
    final max = widget.duration.inMilliseconds.toDouble();
    final value = (_drag ?? widget.position.inMilliseconds.toDouble()).clamp(
      0.0,
      max,
    );
    final style = Theme.of(context).textTheme.labelMedium!
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    // Both labels are as wide as the longest time of this file, so the slider
    // stays where it is while the digits change.
    final painter = TextPainter(
      text: TextSpan(
        text: formatDuration(widget.duration).replaceAll(RegExp(r'\d'), '0'),
        style: style,
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    Widget time(Duration value, TextAlign align) => SizedBox(
      width: width,
      child: Text(
        formatDuration(value),
        maxLines: 1,
        softWrap: false,
        textAlign: align,
        style: style,
      ),
    );
    return Row(
      children: [
        const SizedBox(width: 16),
        time(Duration(milliseconds: value.round()), TextAlign.end),
        Expanded(
          child: Slider(
            max: max,
            value: value,
            onChanged: max == 0 ? null : _move,
            onChangeEnd: (v) {
              _fresh = true;
              widget.onSeek(Duration(milliseconds: v.round()));
              setState(() => _drag = null);
            },
          ),
        ),
        time(widget.duration, TextAlign.start),
        const SizedBox(width: 16),
      ],
    );
  }
}

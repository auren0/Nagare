import 'package:material_ui/material_ui.dart';

import '../../../core/utils/format.dart';

class SeekBar extends StatefulWidget {
  const SeekBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  final Duration position;
  final Duration duration;
  final ValueChanged<Duration> onSeek;

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  /// Milliseconds under the finger while dragging.
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final max = widget.duration.inMilliseconds.toDouble();
    final value = (_drag ?? widget.position.inMilliseconds.toDouble()).clamp(
      0.0,
      max,
    );
    final style = Theme.of(context).textTheme.labelMedium;
    return Row(
      children: [
        const SizedBox(width: 16),
        Text(
          formatDuration(Duration(milliseconds: value.round())),
          style: style,
        ),
        Expanded(
          child: Slider(
            max: max,
            value: value,
            onChanged: max == 0 ? null : (v) => setState(() => _drag = v),
            onChangeEnd: (v) {
              widget.onSeek(Duration(milliseconds: v.round()));
              setState(() => _drag = null);
            },
          ),
        ),
        Text(formatDuration(widget.duration), style: style),
        const SizedBox(width: 16),
      ],
    );
  }
}

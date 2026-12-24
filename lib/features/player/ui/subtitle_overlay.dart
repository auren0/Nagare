import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/providers.dart';

/// Font size of medium subtitles over a picture of [size]: it grows with the
/// area, and on a phone held upright it does not get smaller than can be read.
double subtitleFontSize(Size size) {
  final scale = math.sqrt(
    (size.width * size.height / (1920 * 1080)).clamp(0.0, 1.0),
  );
  // In the small window of picture-in-picture the floor would be too big.
  final floor = math.min(14.0, size.height * 0.11);
  return math.max(40 * scale, floor);
}

/// The current subtitle lines at the bottom of the picture.
class SubtitleOverlay extends ConsumerWidget {
  const SubtitleOverlay({super.key, required this.lines, required this.now});

  final Stream<List<String>> lines;
  final List<String> now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final factor = ref.watch(subtitleSizeProvider).factor;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) => StreamBuilder(
          stream: lines,
          initialData: now,
          builder: (context, snapshot) {
            final text = [
              for (final line in snapshot.data ?? const <String>[])
                if (line.trim().isNotEmpty) line.trim(),
            ].join('\n');
            if (text.isEmpty) return const SizedBox.shrink();
            final size = subtitleFontSize(constraints.biggest) * factor;
            return Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, size),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    backgroundColor: const Color(0xAA000000),
                    shadows: const [Shadow(blurRadius: 3)],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

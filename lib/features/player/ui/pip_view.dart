import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/screen_controls.dart';
import '../providers.dart';

/// In the small picture-in-picture window only the video is shown; the app
/// stays as it was behind it.
class PipView extends ConsumerWidget {
  const PipView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inPip = ref.watch(screenControlsProvider)?.inPip;
    if (inPip == null) return child;
    return ValueListenableBuilder<bool>(
      valueListenable: inPip,
      child: child,
      builder: (context, small, child) => Stack(
        fit: StackFit.expand,
        children: [
          Offstage(offstage: small, child: child),
          if (small)
            ColoredBox(
              color: Colors.black,
              child: ref.watch(mediaPlayerProvider).videoView(),
            ),
        ],
      ),
    );
  }
}

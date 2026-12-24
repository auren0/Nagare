import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/providers.dart';

/// The scroll bar of a page, on every platform, unless it is switched off in
/// the settings. [builder] must give the controller to its scroll view.
class OptionalScrollbar extends ConsumerStatefulWidget {
  const OptionalScrollbar({super.key, required this.builder});

  final Widget Function(ScrollController controller) builder;

  @override
  ConsumerState<OptionalScrollbar> createState() => _OptionalScrollbarState();
}

class _OptionalScrollbarState extends ConsumerState<OptionalScrollbar> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = ref.watch(scrollbarProvider);
    // The desktop would add a bar of its own.
    final behavior = ScrollConfiguration.of(context)
        .copyWith(scrollbars: false);
    final child = ScrollConfiguration(
      behavior: behavior,
      child: widget.builder(_controller),
    );
    // Taking the bar out of the tree would lose the place in the list.
    return Scrollbar(
      controller: _controller,
      thumbVisibility: false,
      interactive: show,
      notificationPredicate: (n) => show && n.depth == 0,
      child: child,
    );
  }
}

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../motion.dart';

/// One row of [AnimatedItems]: listed, coming in, or still folding away.
class ItemEntry<T> {
  ItemEntry._(this.id, this.item);

  final String id;
  T item;

  /// Gone from the list; only its picture is left.
  bool leaving = false;

  /// 0 is gone, 1 is fully there.
  Animation<double> presence = kAlwaysCompleteAnimation;

  AnimationController? _controller;

  /// Where the row comes from after a change of order.
  double _shift = 0;
}

typedef ItemsBuilder<T> = Widget Function(
  BuildContext context,
  List<ItemEntry<T>> entries,
  AnimatedItemsState<T> list,
);

/// Remembers what [items] were, so that rows can come, go and move smoothly.
/// The data is not held back: an item that is gone only leaves its picture.
class AnimatedItems<T> extends StatefulWidget {
  const AnimatedItems({
    super.key,
    required this.items,
    required this.id,
    required this.builder,
    this.lazy = false,
  });

  final List<T> items;
  final String Function(T item) id;
  final ItemsBuilder<T> builder;

  /// The rows are built as they are scrolled to and have one height: only the
  /// built ones are animated, and a change of order slides them.
  final bool lazy;

  @override
  State<AnimatedItems<T>> createState() => AnimatedItemsState<T>();
}

class AnimatedItemsState<T> extends State<AnimatedItems<T>>
    with TickerProviderStateMixin {
  static const _duration = 220;
  static const _stagger = 35;

  late final List<ItemEntry<T>> _entries = [
    for (final item in widget.items) ItemEntry._(widget.id(item), item),
  ];

  /// The rows that are built now.
  final _built = <String, BuildContext>{};

  late final _move = AnimationController(vsync: this, value: 1);

  @override
  void didUpdateWidget(AnimatedItems<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update(animate: motion(context) != Duration.zero);
  }

  void _update({required bool animate}) {
    final before = [..._entries];
    final gone = {for (final entry in before) entry.id: entry};
    var first = -1;
    final next = <ItemEntry<T>>[];
    final added = <(int, ItemEntry<T>)>[];
    for (final (i, item) in widget.items.indexed) {
      final id = widget.id(item);
      var entry = gone.remove(id);
      if (first < 0 && _built.containsKey(id)) first = i;
      if (entry == null) {
        entry = ItemEntry._(id, item);
        added.add((i, entry));
      } else {
        entry.item = item;
        if (entry.leaving) {
          // Brought back while folding away: unfold from where it is.
          entry.leaving = false;
          animate ? entry._controller?.forward() : _settle(entry);
        } else if (!animate) {
          _settle(entry);
        }
      }
      next.add(entry);
    }
    if (animate) {
      first = max(0, first);
      for (final (i, entry) in added) {
        // Far below the view nobody would see it, and rows of no height would
        // make a lazy list build all of them.
        if (widget.lazy && (i < first - 2 || i > first + 24)) continue;
        _enter(entry);
      }
    }
    // A bulk removal arrives one entry at a time: those that have only just
    // started count too, so that the rows still go one after another.
    var left = _entries
        .where((e) => e.leaving && e._controller!.value > 0.85)
        .length;
    ItemEntry<T>? previous;
    for (final entry in before) {
      if (gone.containsKey(entry.id)) {
        if (!animate || (widget.lazy && !_built.containsKey(entry.id))) {
          entry._controller?.dispose();
          continue;
        }
        next.insert(previous == null ? 0 : next.indexOf(previous) + 1, entry);
        if (!entry.leaving) _leave(entry, min(left++, 8) * _stagger);
      }
      previous = entry;
    }
    if (widget.lazy && animate && added.isEmpty && gone.isEmpty) {
      _reorder(before, next);
    }
    _entries
      ..clear()
      ..addAll(next);
  }

  void _settle(ItemEntry<T> entry) {
    entry._controller?.dispose();
    entry._controller = null;
    entry.presence = kAlwaysCompleteAnimation;
  }

  void _enter(ItemEntry<T> entry) {
    final controller = entry._controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _duration),
    );
    entry.presence = controller.drive(CurveTween(curve: Curves.easeInOutCubic));
    _listen(entry, controller);
    controller.forward();
  }

  void _leave(ItemEntry<T> entry, int delay) {
    var controller = entry._controller;
    if (controller == null) {
      controller = entry._controller = AnimationController(
        vsync: this,
        value: 1,
      );
      _listen(entry, controller);
    }
    final total = _duration + delay;
    controller.duration = Duration(milliseconds: total);
    entry.leaving = true;
    // Runs backwards: the first [delay] of the way nothing moves yet.
    entry.presence = controller.drive(
      CurveTween(
        curve: Interval(0, _duration / total, curve: Curves.easeInOutCubic),
      ),
    );
    controller.reverse();
  }

  void _listen(ItemEntry<T> entry, AnimationController controller) {
    controller.addStatusListener((status) {
      if (status != AnimationStatus.dismissed || !entry.leaving) return;
      setState(() => _entries.remove(entry));
      // Not while it is still reporting.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _settle(entry);
      });
    });
  }

  void _reorder(List<ItemEntry<T>> before, List<ItemEntry<T>> after) {
    final was = {for (final (i, entry) in before.indexed) entry.id: i};
    if (after.indexed.every((e) => was[e.$2.id] == e.$1)) return;
    // Of the frame on screen; context.size may not be asked while building.
    final box = _built.values.firstOrNull?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final height = box.size.height;
    for (final (i, entry) in after.indexed) {
      entry._shift = ((was[entry.id]! - i) * height).clamp(-600.0, 600.0);
    }
    _move
      ..duration = const Duration(milliseconds: 280)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry._controller?.dispose();
    }
    _move.dispose();
    super.dispose();
  }

  /// A row that fades and folds by its entry.
  Widget row(ItemEntry<T> entry, Widget child) => track(
    entry,
    FadeTransition(
      opacity: entry.presence,
      child: SizeTransition(
        sizeFactor: entry.presence,
        alignment: Alignment.topCenter,
        child: child,
      ),
    ),
  );

  /// Keeps [child] out of reach while it leaves and slides it after sorting.
  Widget track(ItemEntry<T> entry, Widget child) => _Tracked(
    key: ValueKey(entry.id),
    id: entry.id,
    built: _built,
    child: AnimatedBuilder(
      animation: _move,
      builder: (context, child) => Transform.translate(
        offset: Offset(
          0,
          entry._shift * (1 - Curves.easeInOutCubic.transform(_move.value)),
        ),
        child: child,
      ),
      child: IgnorePointer(
        ignoring: entry.leaving,
        child: ExcludeSemantics(excluding: entry.leaving, child: child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => widget.builder(context, _entries, this);
}

class _Tracked extends StatefulWidget {
  const _Tracked({
    super.key,
    required this.id,
    required this.built,
    required this.child,
  });

  final String id;
  final Map<String, BuildContext> built;
  final Widget child;

  @override
  State<_Tracked> createState() => _TrackedState();
}

class _TrackedState extends State<_Tracked> {
  @override
  void initState() {
    super.initState();
    widget.built[widget.id] = context;
  }

  @override
  void dispose() {
    if (widget.built[widget.id] == context) widget.built.remove(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

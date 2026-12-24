import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Equal cards in one or two columns. A card takes [presence] of a place, so
/// the ones after a leaving card slide into it, across columns too.
class SlotGrid extends MultiChildRenderObjectWidget {
  const SlotGrid({
    super.key,
    required this.presence,
    required this.minColumn,
    required this.maxWidth,
    required this.gap,
    required super.children,
  });

  /// One per child, from 0 (gone) to 1.
  final List<double> presence;

  /// Two columns once both are this wide.
  final double minColumn;

  /// Of a single column, which is centered.
  final double maxWidth;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSlotGrid(presence, minColumn, maxWidth, gap);

  @override
  // ignore: library_private_types_in_public_api
  void updateRenderObject(BuildContext context, _RenderSlotGrid renderObject) {
    if (listEquals(renderObject.presence, presence)) return;
    renderObject
      ..presence = presence
      ..markNeedsLayout();
  }
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderSlotGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  _RenderSlotGrid(this.presence, this.minColumn, this.maxWidth, this.gap);

  List<double> presence;
  final double minColumn;
  final double maxWidth;
  final double gap;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  @override
  void performLayout() {
    final available = constraints.maxWidth;
    final columns = available >= minColumn * 2 + gap ? 2 : 1;
    final width = columns == 2
        ? (available - gap) / 2
        : available.clamp(0.0, maxWidth);
    final left = columns == 2 ? 0.0 : (available - width) / 2;
    var height = 0.0;
    var child = firstChild;
    while (child != null) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      if (child.size.height > height) height = child.size.height;
      child = childAfter(child);
    }
    Offset place(int slot) => Offset(
      left + (slot % columns) * (width + gap),
      (slot ~/ columns) * height,
    );
    var before = 0.0;
    var i = 0;
    child = firstChild;
    while (child != null) {
      final slot = before.floor();
      (child.parentData! as _Slot).offset = Offset.lerp(
        place(slot),
        place(slot + 1),
        before - slot,
      )!;
      before += presence[i++];
      child = childAfter(child);
    }
    double rows(int count) => ((count + columns - 1) ~/ columns) * height;
    final whole = before.floor();
    size = constraints.constrain(
      Size(
        available,
        rows(whole) + (rows(whole + 1) - rows(whole)) * (before - whole),
      ),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // The ones coming and going lie under those that slide over them.
    for (final moving in [true, false]) {
      var child = firstChild;
      var i = 0;
      while (child != null) {
        final data = child.parentData! as _Slot;
        if (presence[i++] < 1 == moving) {
          context.paintChild(child, data.offset + offset);
        }
        child = data.nextSibling;
      }
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

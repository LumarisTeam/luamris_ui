import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';

import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';
import 'mc_list_tile.dart';
import 'mc_popover_menu.dart';
import 'mc_section_rows.dart';

/// A form or settings row that shows its current value and picks another one
/// from an [McPopoverMenu], like SwiftUI's menu-style `Picker`.
///
/// Use it inside a `McSection` or `McFormSection`, or on its own. Null means
/// that nothing is selected, so an entry for "none" needs a value of its own.
///
/// ```dart
/// McMenuTile<int>(
///   title: const Text('学期'),
///   placeholder: '请选择',
///   items: const [
///     McPopoverMenuItem(value: 0, label: '第一学期'),
///     McPopoverMenuItem(value: 1, label: '第二学期'),
///   ],
///   selectedValue: _term,
///   onSelected: (value) => setState(() => _term = value),
/// )
/// ```
class McMenuTile<T extends Object> extends StatefulWidget {
  const McMenuTile({
    super.key,
    required this.title,
    this.leading,
    required this.items,
    this.selectedValue,
    required this.onSelected,
    this.placeholder,
    this.enabled = true,
    this.loading = false,
  });

  /// Names the row. It must not handle taps itself.
  final Widget title;
  final Widget? leading;

  /// Menu entries. The row does not open while there are none.
  final List<McPopoverMenuItem<T>> items;

  /// The row shows the label of the item with this value.
  final T? selectedValue;

  final ValueChanged<T> onSelected;

  /// Shown while no item matches [selectedValue].
  final String? placeholder;

  final bool enabled;

  /// Replaces the chevron with a spinner and keeps the menu closed, for example
  /// while [items] are being fetched.
  final bool loading;

  @override
  State<McMenuTile<T>> createState() => _McMenuTileState<T>();
}

class _McMenuTileState<T extends Object> extends State<McMenuTile<T>> {
  static const double _menuWidth = 224;
  static const double _menuFontSize = 15;
  static const double _indicatorSize = 16;
  static const Duration _releaseFadeDuration = Duration(milliseconds: 150);

  bool _pressed = false;
  bool _hovered = false;

  bool get _interactive =>
      widget.enabled && !widget.loading && widget.items.isNotEmpty;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  void didUpdateWidget(McMenuTile<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive) _pressed = false;
  }

  String? get _selectedLabel {
    for (final item in widget.items) {
      if (item.value == widget.selectedValue) return item.label;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final pressed = _pressed && _interactive;
    final textScaler = MediaQuery.textScalerOf(context);

    final menu = McPopoverMenu<T>(
      items: widget.items,
      selectedValue: widget.selectedValue,
      onSelected: widget.onSelected,
      enabled: _interactive,
      openOnLongPress: true,
      // Longer labels fit when text is large; the menu stays on screen itself.
      width: _menuWidth * textScaler.scale(_menuFontSize) / _menuFontSize,
      // The alignment of the menu is physical: start is always left.
      alignment: Directionality.of(context) == TextDirection.rtl
          ? McPopoverMenuAlignment.start
          : McPopoverMenuAlignment.end,
      child: AnimatedContainer(
        duration: pressed || McMotion.reduceMotionOf(context)
            ? Duration.zero
            : _releaseFadeDuration,
        curve: Curves.easeOut,
        decoration: ShapeDecoration(
          color: pressed
              ? m.selectionFill
              : _hovered && _interactive
              ? m.cardOverlay
              : const Color(0x00000000),
          shape: McSmoothCorners.shape(
            McSectionScope.contains(context)
                ? BorderRadius.zero
                : McRadii.cardBorder,
          ),
        ),
        // Without onTap, which would win over the tap that opens the menu.
        child: McListTile(
          enabled: widget.enabled,
          leading: widget.leading,
          title: _TitleAndValue(
            textDirection: Directionality.of(context),
            children: [widget.title, _buildValue(m)],
          ),
        ),
      ),
    );

    return MergeSemantics(
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        // Only watches the press: the menu inside always wins the tap.
        child: GestureDetector(
          excludeFromSemantics: true,
          onTapDown: _interactive ? (_) => _setPressed(true) : null,
          onTapCancel: _interactive ? () => _setPressed(false) : null,
          child: menu,
        ),
      ),
    );
  }

  Widget _buildValue(McTheme m) {
    final label = _selectedLabel;
    final text = label ?? widget.placeholder;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (text != null) ...[
          Flexible(
            child: Semantics(
              value: text,
              child: ExcludeSemantics(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: label != null && widget.enabled
                        ? m.secondaryLabel
                        : m.tertiaryLabel,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        SizedBox.square(
          dimension: _indicatorSize,
          child: widget.loading
              ? const CupertinoActivityIndicator(radius: _indicatorSize / 2)
              : Icon(
                  CupertinoIcons.chevron_up_chevron_down,
                  size: _indicatorSize,
                  color: m.tertiaryLabel,
                ),
        ),
      ],
    );
  }
}

/// Puts a title at the start and a value at the end.
///
/// The value may use all the room a short title leaves, and at least half of
/// the row next to a long one, which then wraps.
class _TitleAndValue extends MultiChildRenderObjectWidget {
  const _TitleAndValue({required this.textDirection, required super.children});

  final TextDirection textDirection;

  @override
  _RenderTitleAndValue createRenderObject(BuildContext context) =>
      _RenderTitleAndValue(textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTitleAndValue renderObject,
  ) => renderObject.textDirection = textDirection;
}

class _TitleAndValueParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleAndValue extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleAndValueParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleAndValueParentData> {
  _RenderTitleAndValue(this._textDirection);

  static const double _gap = McSpacing.sm;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _title => firstChild!;
  RenderBox get _value => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleAndValueParentData) {
      child.parentData = _TitleAndValueParentData();
    }
  }

  (Size title, Size value) _layoutChildren(
    BoxConstraints constraints,
    ChildLayouter layout,
  ) {
    final width = constraints.maxWidth;
    var title = layout(_title, BoxConstraints(maxWidth: width));
    final value = layout(
      _value,
      BoxConstraints(maxWidth: math.max(width / 2, width - _gap - title.width)),
    );
    final room = math.max(0.0, width - _gap - value.width);
    if (title.width > room) {
      title = layout(_title, BoxConstraints(maxWidth: room));
    }
    return (title, value);
  }

  Size _sizeFor(BoxConstraints constraints, Size title, Size value) =>
      constraints.constrain(
        Size(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : title.width + _gap + value.width,
          math.max(title.height, value.height),
        ),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (title, value) = _layoutChildren(
      constraints,
      ChildLayoutHelper.dryLayoutChild,
    );
    return _sizeFor(constraints, title, value);
  }

  @override
  void performLayout() {
    final (title, value) = _layoutChildren(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    size = _sizeFor(constraints, title, value);
    final rtl = _textDirection == TextDirection.rtl;
    void place(RenderBox child, Size childSize, {required bool left}) {
      (child.parentData! as _TitleAndValueParentData).offset = Offset(
        left ? 0 : size.width - childSize.width,
        (size.height - childSize.height) / 2,
      );
    }

    place(_title, title, left: !rtl);
    place(_value, value, left: rtl);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _title.getMinIntrinsicWidth(double.infinity) +
      _gap +
      _value.getMinIntrinsicWidth(double.infinity);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _title.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _value.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

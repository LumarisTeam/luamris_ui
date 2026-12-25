import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mc_context.dart';
import '../theme/mc_spacing.dart';

/// Marks where the separator below a section row starts, like SwiftUI's
/// `listRowSeparatorLeading` alignment guide.
///
/// `McListTile` and `McEventTile` already mark their title. Wrap the text of a
/// custom row in this to line its separator up with it.
class McSeparatorAnchor extends SingleChildRenderObjectWidget {
  const McSeparatorAnchor({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSeparatorAnchor();
}

class _RenderSeparatorAnchor extends RenderProxyBox {}

/// Tells rows that they sit in a section, which supplies their corners.
class McSectionScope extends InheritedWidget {
  const McSectionScope({super.key, required super.child});

  static bool contains(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<McSectionScope>() != null;

  @override
  bool updateShouldNotify(McSectionScope oldWidget) => false;
}

const double _thickness = 1;

/// About `#E7E7E7` on a white card and `#383838` on a dark one, as in iOS.
Color _separatorColor(BuildContext context) {
  final m = context.mc;
  final dark = m.brightness == Brightness.dark;
  return m.separator.withValues(
    alpha: MediaQuery.maybeHighContrastOf(context) ?? false
        ? (dark ? 0.9 : 0.32)
        : (dark ? 0.5 : 0.12),
  );
}

/// Distance from the leading edge of [row] to its [McSeparatorAnchor].
///
/// Adds up layout offsets and ignores transforms, so rows that slide in do not
/// drag their separator along.
double? _textStart(RenderBox row, TextDirection direction) {
  double? find(RenderObject node, double left) {
    if (node is _RenderSeparatorAnchor) {
      return direction == TextDirection.rtl
          ? row.size.width - left - node.size.width
          : left;
    }
    if (node is RenderMcSectionRows) return null;
    double? found;
    node.visitChildren((child) {
      if (found != null || child is! RenderBox) return;
      final data = child.parentData;
      found = find(child, data is BoxParentData ? left + data.offset.dx : left);
    });
    return found;
  }

  return find(row, 0);
}

/// Separator that ends at [bottom], below a row whose text starts at [start].
Rect _separatorRect(
  double start,
  double bottom,
  double width,
  TextDirection direction,
) {
  const end = McSpacing.listDividerIndent;
  final rtl = direction == TextDirection.rtl;
  return Rect.fromLTRB(
    rtl ? end : start,
    bottom - _thickness,
    width - (rtl ? start : end),
    bottom,
  );
}

/// Rows of a section, stacked with a separator between each pair.
class McSectionRows extends StatelessWidget {
  const McSectionRows({super.key, required this.children, this.dividerIndent});

  final List<Widget> children;

  /// Overrides where separators start. By default each one starts at the text
  /// of the row above it.
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) => McSectionScope(
    child: _SectionRows(
      indent: dividerIndent,
      color: _separatorColor(context),
      textDirection: Directionality.of(context),
      children: children,
    ),
  );
}

class _SectionRows extends MultiChildRenderObjectWidget {
  const _SectionRows({
    required this.indent,
    required this.color,
    required this.textDirection,
    required super.children,
  });

  final double? indent;
  final Color color;
  final TextDirection textDirection;

  @override
  RenderMcSectionRows createRenderObject(BuildContext context) =>
      RenderMcSectionRows(
        indent: indent,
        color: color,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMcSectionRows renderObject,
  ) => renderObject
    ..indent = indent
    ..color = color
    ..textDirection = textDirection;
}

/// Column that paints the separators itself, because only after layout is it
/// known where the text of each row starts.
class RenderMcSectionRows extends RenderFlex {
  RenderMcSectionRows({
    required this._indent,
    required this._color,
    required TextDirection super.textDirection,
  }) : super(
         direction: Axis.vertical,
         mainAxisSize: MainAxisSize.min,
         crossAxisAlignment: CrossAxisAlignment.stretch,
       );

  double? _indent;
  set indent(double? value) {
    if (_indent == value) return;
    _indent = value;
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  /// Separators in local coordinates. Rows without height, such as a hidden
  /// optional row, get none.
  @visibleForTesting
  List<Rect> get separators {
    final rects = <Rect>[];
    RenderBox? above;
    for (var row = firstChild; row != null; row = childAfter(row)) {
      if (row.size.height == 0) continue;
      if (above != null) {
        final bottom = (row.parentData! as FlexParentData).offset.dy;
        final start =
            _indent ??
            _textStart(above, textDirection!) ??
            McSpacing.listDividerIndent;
        rects.add(_separatorRect(start, bottom, size.width, textDirection!));
      }
      above = row;
    }
    return rects;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final paint = Paint()..color = _color;
    for (final rect in separators) {
      if (rect.width > 0) context.canvas.drawRect(rect.shift(offset), paint);
    }
  }
}

/// Row of a lazily built section, which paints the separator below itself.
class McSeparatedRow extends SingleChildRenderObjectWidget {
  const McSeparatedRow({
    super.key,
    this.separated = true,
    required Widget super.child,
  });

  /// False for the last row.
  final bool separated;

  @override
  RenderMcSeparatedRow createRenderObject(BuildContext context) =>
      RenderMcSeparatedRow(
        _separatorColor(context),
        Directionality.of(context),
        separated: separated,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMcSeparatedRow renderObject,
  ) => renderObject
    ..separated = separated
    ..color = _separatorColor(context)
    ..textDirection = Directionality.of(context);
}

class RenderMcSeparatedRow extends RenderProxyBox {
  RenderMcSeparatedRow(
    this._color,
    this._textDirection, {
    required this._separated,
  });

  bool _separated;
  set separated(bool value) {
    if (_separated == value) return;
    _separated = value;
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsPaint();
  }

  @visibleForTesting
  Rect? get separator => !_separated
      ? null
      : _separatorRect(
          _textStart(this, _textDirection) ?? McSpacing.listDividerIndent,
          size.height,
          size.width,
          _textDirection,
        );

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final rect = separator;
    if (rect != null && rect.width > 0) {
      context.canvas.drawRect(rect.shift(offset), Paint()..color = _color);
    }
  }
}

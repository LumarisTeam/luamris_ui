import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/physics.dart';

/// Highlight of a Liquid Glass menu that glides to the row under the finger.
///
/// Its two edges follow separate springs. The one in the direction of travel
/// is faster, so the shape stretches on the way and settles with a wobble.
class McMenuHighlight extends StatefulWidget {
  const McMenuHighlight({
    super.key,
    required this.row,
    required this.color,
    required this.radius,
    required this.animate,
  });

  /// Highlighted row in local coordinates, or null to fade out.
  final Rect? row;
  final Color color;
  final double radius;
  final bool animate;

  @override
  State<McMenuHighlight> createState() => _McMenuHighlightState();
}

class _McMenuHighlightState extends State<McMenuHighlight>
    with TickerProviderStateMixin {
  static const SpringDescription _leading = SpringDescription(
    mass: 1,
    stiffness: 620,
    damping: 34,
  );
  static const SpringDescription _trailing = SpringDescription(
    mass: 1,
    stiffness: 260,
    damping: 22,
  );

  /// How much smaller than the row it starts when it first appears.
  static const double _popInset = 8;

  late final AnimationController _top = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _bottom = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _opacity = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 180),
  );

  @override
  void initState() {
    super.initState();
    _moveTo(widget.row);
  }

  @override
  void didUpdateWidget(McMenuHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.row != oldWidget.row) _moveTo(widget.row);
  }

  @override
  void dispose() {
    _top.dispose();
    _bottom.dispose();
    _opacity.dispose();
    super.dispose();
  }

  void _moveTo(Rect? row) {
    if (!widget.animate) {
      _opacity.value = row == null ? 0 : 1;
      if (row != null) {
        _top.value = row.top;
        _bottom.value = row.bottom;
      }
      return;
    }
    if (row == null) {
      _opacity.reverse();
      return;
    }
    if (_opacity.value == 0) {
      _top.value = row.top + _popInset;
      _bottom.value = row.bottom - _popInset;
    }
    _opacity.forward();
    final down = row.center.dy >= (_top.value + _bottom.value) / 2;
    _spring(_top, row.top, down ? _trailing : _leading);
    _spring(_bottom, row.bottom, down ? _leading : _trailing);
  }

  void _spring(
    AnimationController edge,
    double target,
    SpringDescription spring,
  ) => edge.animateWith(
    SpringSimulation(spring, edge.value, target, edge.velocity),
  );

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _HighlightPainter(
      top: _top,
      bottom: _bottom,
      opacity: _opacity,
      restHeight: widget.row?.height,
      color: widget.color,
      radius: widget.radius,
    ),
  );
}

class _HighlightPainter extends CustomPainter {
  _HighlightPainter({
    required this.top,
    required this.bottom,
    required this.opacity,
    required this.restHeight,
    required this.color,
    required this.radius,
  }) : super(repaint: Listenable.merge([top, bottom, opacity]));

  final Animation<double> top;
  final Animation<double> bottom;
  final Animation<double> opacity;
  final double? restHeight;
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity.value == 0) return;
    final height = math.max(8.0, bottom.value - top.value);
    // Narrower while stretched, wider while squashed, like something soft.
    final stretch = height - (restHeight ?? height);
    final inset = (stretch * 0.12).clamp(-2.0, 7.0);
    canvas.drawRSuperellipse(
      RSuperellipse.fromLTRBR(
        inset,
        top.value,
        size.width - inset,
        top.value + height,
        Radius.circular(math.min(radius, height / 2)),
      ),
      Paint()..color = color.withValues(alpha: color.a * opacity.value),
    );
  }

  @override
  bool shouldRepaint(_HighlightPainter oldDelegate) =>
      restHeight != oldDelegate.restHeight ||
      color != oldDelegate.color ||
      radius != oldDelegate.radius;
}

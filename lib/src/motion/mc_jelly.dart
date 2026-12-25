import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassSpring, OffsetSpringBuilder, SpringBuilder;
// Not exported by the package. Safe while its version is pinned exactly;
// recheck on every bump.
// ignore: implementation_imports
import 'package:liquid_glass_widgets/src/renderer/liquid_glass_renderer.dart'
    show LiquidGlassSelfScaleScope, RawLiquidStretch;

import '../theme/mc_glass.dart';
import 'mc_motion.dart';

/// Springs behind the Liquid Glass "jelly" motion.
abstract final class McJelly {
  /// Surfaces that appear: grow past their size once, then settle.
  static const SpringDescription open = SpringDescription(
    mass: 1,
    stiffness: 289,
    damping: 22,
  );

  /// Height of a surface that appears. Slower and looser than [open], so the
  /// surface wobbles instead of landing in one piece.
  static const SpringDescription openHeight = SpringDescription(
    mass: 1,
    stiffness: 210,
    damping: 15,
  );

  /// Surfaces that collapse back into their trigger.
  static const SpringDescription close = SpringDescription(
    mass: 1,
    stiffness: 324,
    damping: 31,
  );

  /// Touch-down inflation.
  static final SpringDescription press = GlassSpring.snappy(
    duration: const Duration(milliseconds: 250),
    extraBounce: 0.1,
  );

  /// Release: one clear undershoot, then rest.
  static final SpringDescription release = GlassSpring.bouncy(
    duration: const Duration(milliseconds: 360),
    extraBounce: 0.15,
  );

  /// Whether jelly motion applies at [context]: Liquid Glass is on and the
  /// system does not ask for reduced motion.
  static bool isActive(BuildContext context) =>
      McGlassTheme.isLiquid(context) && !McMotion.reduceMotionOf(context);
}

/// Scales [child] by a spring's [value], and squashes or stretches it with the
/// spring's [velocity] while keeping its area.
class McJellyTransform extends StatelessWidget {
  const McJellyTransform({
    super.key,
    required this.value,
    required this.velocity,
    required this.child,
    this.from = 0.86,
    this.alignment = Alignment.center,
  });

  /// 0 = scaled to [from], 1 = natural size. May overshoot.
  final double value;

  /// Change of [value] per second.
  final double velocity;
  final double from;
  final Alignment alignment;
  final Widget child;

  static const double _squashPerVelocity = 0.01;
  static const double _maxSquash = 0.07;

  @override
  Widget build(BuildContext context) {
    final scale = (from + (1 - from) * value).clamp(0.01, 2.0);
    final squash = (velocity * _squashPerVelocity).clamp(
      -_maxSquash,
      _maxSquash,
    );
    return _GlassScale(
      x: scale * (1 - squash),
      y: scale * (1 + squash),
      alignment: alignment,
      child: child,
    );
  }
}

class _GlassScale extends StatelessWidget {
  const _GlassScale({
    required this.x,
    required this.y,
    required this.alignment,
    required this.child,
  });

  final double x;
  final double y;
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => LiquidGlassSelfScaleScope(
    // The page behind holds still while the glass scales, so the refraction
    // has to follow the live transform instead of freezing.
    selfScaled: LiquidGlassSelfScaleScope.of(context) || x < 1 || y < 1,
    child: Transform(
      alignment: alignment,
      transform: Matrix4.diagonal3Values(x, y, 1),
      child: child,
    ),
  );
}

/// Plays a jelly entrance once when [child] first appears.
///
/// Does nothing for frosted glass or with reduced motion.
class McJellyPop extends StatefulWidget {
  const McJellyPop({
    super.key,
    required this.child,
    this.from = 0.76,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final double from;
  final Alignment alignment;

  @override
  State<McJellyPop> createState() => _McJellyPopState();
}

class _McJellyPopState extends State<McJellyPop> with TickerProviderStateMixin {
  late final AnimationController _width = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _height = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = McJelly.isActive(context);
    if (!active) _width.value = _height.value = 1;
    if (_started) return;
    _started = true;
    if (!active) return;
    for (final (controller, spring) in [
      (_width, McJelly.open),
      (_height, McJelly.openHeight),
    ]) {
      controller.value = 0;
      controller.animateWith(
        SpringSimulation(spring, 0, 1, 0, snapToEnd: true),
      );
    }
  }

  @override
  void dispose() {
    _width.dispose();
    _height.dispose();
    super.dispose();
  }

  double _scale(double value) => widget.from + (1 - widget.from) * value;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_width, _height]),
    child: widget.child,
    builder: (context, child) => _GlassScale(
      x: _scale(_width.value),
      y: _scale(_height.value),
      alignment: widget.alignment,
      child: child!,
    ),
  );
}

/// Inflates [child] while it is pressed, stretches it toward a dragging finger
/// and lets it wobble back on release.
///
/// Only observes pointers, so [child] keeps its own gestures. Inside a
/// scrollable the press ends as soon as the finger starts to scroll. Does
/// nothing for frosted glass or with reduced motion.
class McJellyPress extends StatefulWidget {
  const McJellyPress({
    super.key,
    required this.child,
    this.enabled = true,
    this.growth = 12,
  });

  final Widget child;
  final bool enabled;

  /// How many logical pixels the longest side grows while pressed. iOS grows
  /// buttons by about the same number of points whatever their size.
  final double growth;

  @override
  State<McJellyPress> createState() => _McJellyPressState();
}

class _McJellyPressState extends State<McJellyPress> {
  static const double _stretch = 0.5;
  static const double _resistance = 0.02;

  int? _pointer;
  Offset _origin = Offset.zero;
  Offset? _drag;

  void _onDown(PointerDownEvent event) {
    if (_pointer != null || !widget.enabled || !McJelly.isActive(context)) {
      return;
    }
    _pointer = event.pointer;
    _origin = event.position;
    setState(() => _drag = Offset.zero);
  }

  void _onMove(PointerMoveEvent event) {
    // Events keep coming after the button is removed under the finger.
    if (!mounted || event.pointer != _pointer || _drag == null) return;
    final delta = event.position - _origin;
    final distance = delta.distance;
    if (Scrollable.maybeOf(context) != null) {
      if (distance > kTouchSlop) setState(() => _drag = null);
      return;
    }
    setState(() => _drag = delta / (1 + distance * _resistance));
  }

  void _onEnd(PointerEvent event) {
    if (!mounted || event.pointer != _pointer) return;
    _pointer = null;
    if (_drag != null) setState(() => _drag = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!McGlassTheme.isLiquid(context)) return widget.child;
    // Keep the tree the same while disabled, so a button that disables itself
    // on tap still releases, and [child] is never remounted mid-press.
    final pressed = _drag != null && widget.enabled;
    return Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onEnd,
      onPointerCancel: _onEnd,
      child: OffsetSpringBuilder(
        value: pressed ? _drag! : Offset.zero,
        spring: pressed ? GlassSpring.interactive() : McJelly.release,
        child: widget.child,
        builder: (context, offset, child) => SpringBuilder(
          value: pressed ? 1 : 0,
          spring: pressed ? McJelly.press : McJelly.release,
          child: child,
          builder: (context, press, child) => LiquidGlassSelfScaleScope(
            selfScaled: LiquidGlassSelfScaleScope.of(context) || press < 0,
            child: RawLiquidStretch(
              stretchPixels: offset * _stretch,
              pressGrowthPixels: press * widget.growth,
              anchorStretch: true,
              child: child!,
            ),
          ),
        ),
      ),
    );
  }
}

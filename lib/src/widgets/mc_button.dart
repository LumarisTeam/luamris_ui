import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_jelly.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';

// =============================================================================
// McButton — unified button with named constructors per variant
// =============================================================================

enum _McButtonVariant { primary, secondary, ghost, danger }

/// Size presets matching iOS button dimensions.
enum McButtonSize {
  /// Compact capsule button (min height 28pt, 6×12 padding, 14pt label).
  small,

  /// Medium capsule button (min height 32pt, 10×15 padding, 15pt label).
  medium,

  /// Full-size button (min height 44pt, 16×20 padding, 16pt label).
  large,
}

/// A single button class covering all visual styles via named constructors.
///
/// ```dart
/// McButton.primary(onPressed: () {}, child: const Text('确认'));
/// McButton.secondary(onPressed: () {}, child: const Text('取消'));
/// McButton.ghost(onPressed: () {}, child: const Text('了解更多'));
/// McButton.danger(onPressed: () {}, child: const Text('删除'));
/// ```
///
/// With Liquid Glass every filled button is a capsule that swells when pressed,
/// as in iOS 26. Otherwise it keeps the classic rounded rectangle.
class McButton extends StatelessWidget {
  final _McButtonVariant _variant;
  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsets? padding;

  /// Shown before [child].
  final Widget? icon;

  /// Replaces [icon] with a spinner and ignores taps, without looking disabled.
  final bool loading;

  /// Fills the available width, for the main action of a page or a row of
  /// equal buttons. The parent must limit the width.
  final bool expand;

  /// Optional size preset (`small`, `medium`, `large`).
  ///
  /// When omitted, keeps the classic variant-specific padding and radius.
  final McButtonSize? size;

  /// Corner radius override. Defaults to a capsule with Liquid Glass and for
  /// [McButtonSize.small] and [McButtonSize.medium], otherwise to
  /// [McRadii.navigation] (12).
  final double? radius;

  /// Filled primary action button.
  const McButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.primary;

  /// Secondary button with a neutral fill.
  const McButton.secondary({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.secondary;

  /// Transparent button — no background fill.
  const McButton.ghost({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.ghost;

  /// Destructive / danger button — red fill.
  const McButton.danger({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.danger;

  EdgeInsets _paddingFor({required bool liquid}) {
    if (padding != null) return padding!;
    if (size != null) {
      return switch (size!) {
        McButtonSize.small => const EdgeInsets.symmetric(
          vertical: 6,
          horizontal: 12,
        ),
        McButtonSize.medium => EdgeInsets.symmetric(
          vertical: liquid ? 7 : 10,
          horizontal: 15,
        ),
        McButtonSize.large => EdgeInsets.symmetric(
          vertical: liquid ? 14 : 16,
          horizontal: 20,
        ),
      };
    }
    if (_variant == _McButtonVariant.ghost) {
      return const EdgeInsets.symmetric(vertical: 12, horizontal: 16);
    }
    if (liquid) return const EdgeInsets.symmetric(vertical: 14, horizontal: 24);
    return EdgeInsets.symmetric(
      vertical: 16,
      horizontal: _variant == _McButtonVariant.secondary ? 18 : 20,
    );
  }

  double _radiusFor({required bool liquid}) {
    if (radius != null) return radius!;
    if (liquid) return McRadii.pill;
    return switch (size) {
      McButtonSize.small || McButtonSize.medium => McRadii.pill,
      McButtonSize.large || null => McRadii.navigation,
    };
  }

  double get _minHeight => switch (size) {
    McButtonSize.small => 28,
    McButtonSize.medium => 32,
    McButtonSize.large => McSpacing.minTouchTarget,
    null => 0,
  };

  double get _fontSize => switch (size) {
    McButtonSize.small => 14,
    McButtonSize.medium => 15,
    McButtonSize.large || null => 16,
  };

  (Color?, Color) _colorsOf(BuildContext context, {required bool liquid}) {
    final m = context.mc;
    final disabled = onPressed == null && !loading;
    if (liquid && disabled && _variant != _McButtonVariant.ghost) {
      // iOS shows a disabled prominent button as a neutral one.
      return (
        McGlass.trackFillOf(context),
        m.foreground.withValues(alpha: 0.35),
      );
    }
    return switch (_variant) {
      _McButtonVariant.primary => (
        disabled ? m.primary.withValues(alpha: 0.45) : m.primary,
        m.primaryForeground,
      ),
      _McButtonVariant.secondary => (
        // An opaque near-white fill disappears on light surfaces.
        !liquid
            ? m.secondary
            : McGlass.isInside(context)
            ? McGlass.controlFillOf(context)
            : McGlass.contentFillOf(context),
        disabled ? m.mutedForeground : m.secondaryForeground,
      ),
      _McButtonVariant.ghost => (
        null,
        disabled ? m.mutedForeground : m.primary,
      ),
      _McButtonVariant.danger => (
        disabled ? m.destructive.withValues(alpha: 0.45) : m.destructive,
        m.primaryForeground,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final liquid = McGlassTheme.isLiquid(context);
    final disabled = onPressed == null || loading;
    final r = _radiusFor(liquid: liquid);
    final (bg, fg) = _colorsOf(context, liquid: liquid);
    final isGhost = _variant == _McButtonVariant.ghost;

    Widget label = child;
    final Widget? leading = loading
        ? CupertinoActivityIndicator(radius: _fontSize / 2, color: fg)
        : icon;
    if (leading != null) {
      label = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconTheme.merge(
            data: IconThemeData(color: fg, size: _fontSize + 2),
            child: leading,
          ),
          const SizedBox(width: 6),
          Flexible(child: child),
        ],
      );
    }

    final content = DefaultTextStyle(
      style: TextStyle(
        color: fg,
        fontSize: _fontSize,
        fontWeight: liquid ? FontWeight.w600 : FontWeight.w700,
      ),
      textAlign: expand ? TextAlign.center : null,
      child: label,
    );

    Widget body = Padding(
      padding: _paddingFor(liquid: liquid),
      child: content,
    );
    if (_minHeight > 0) {
      body = ConstrainedBox(
        constraints: BoxConstraints(minHeight: _minHeight),
        child: Center(widthFactor: 1, heightFactor: 1, child: body),
      );
    } else if (liquid && !isGhost) {
      // Centers the label when the parent stretches the button.
      body = Center(widthFactor: 1, heightFactor: 1, child: body);
    }

    if (expand) {
      body = SizedBox(
        width: double.infinity,
        child: Center(heightFactor: 1, child: body),
      );
    }

    // The fill is painted inside the button so the pressed-state opacity
    // applies to it, and so it can use the smooth corner shape.
    if (bg != null) {
      final isTinted =
          _variant != _McButtonVariant.secondary && onPressed != null;
      body = DecoratedBox(
        decoration: ShapeDecoration(
          color: bg,
          shape: liquid && r == McRadii.pill
              ? const StadiumBorder()
              : McSmoothCorners.shape(BorderRadius.circular(r)),
        ),
        child: liquid && r == McRadii.pill
            ? CustomPaint(
                foregroundPainter: _RimPainter(strength: isTinted ? 1 : 0.5),
                child: body,
              )
            : body,
      );
    }

    final jelly = !isGhost && McJelly.isActive(context);
    return McJellyPress(
      enabled: !isGhost && !disabled,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        pressedOpacity: isGhost
            ? 0.45
            : jelly
            ? 0.85
            : 0.68,
        foregroundColor: fg,
        borderRadius: BorderRadius.circular(r),
        onPressed: loading ? null : onPressed,
        child: body,
      ),
    );
  }
}

/// The light edge that glass capsules have, without sampling the page behind.
class _RimPainter extends CustomPainter {
  const _RimPainter({required this.strength});

  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 1.0;
    final rect = (Offset.zero & size).deflate(width / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.shortestSide / 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0, 0.4, 0.6, 1],
          colors: [
            for (final alpha in const [0.5, 0.08, 0.08, 0.36])
              Color.fromRGBO(255, 255, 255, alpha * strength),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RimPainter oldDelegate) =>
      strength != oldDelegate.strength;
}

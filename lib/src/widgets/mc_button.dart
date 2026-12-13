import 'package:cupertino_ui/cupertino_ui.dart';

import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';

// =============================================================================
// McButton — unified button with named constructors per variant
// =============================================================================

enum _McButtonVariant { primary, secondary, ghost, danger }

/// Size presets matching iOS 17/18 HIG button dimensions.
enum McButtonSize {
  /// Compact capsule button (min height 28pt, 6×12 padding, 14pt label).
  small,

  /// Medium capsule button (min height 32pt, 10×15 padding, 15pt label).
  medium,

  /// Full-size rounded button (min height 44pt, 16×20 padding, 16pt label).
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
class McButton extends StatelessWidget {
  final _McButtonVariant _variant;
  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsets? padding;

  /// Optional HIG size preset (`small`, `medium`, `large`).
  ///
  /// When omitted, keeps the classic variant-specific padding and radius.
  final McButtonSize? size;

  /// Corner radius override. Defaults to [McRadii.navigation] (12) for
  /// classic / [McButtonSize.large], or capsule ([McRadii.pill]) for
  /// [McButtonSize.small] and [McButtonSize.medium].
  final double? radius;

  /// Filled primary action button.
  const McButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.primary;

  /// Secondary / outline-style button with muted background.
  const McButton.secondary({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.secondary;

  /// Transparent button — no background fill.
  const McButton.ghost({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.ghost;

  /// Destructive / danger button — red fill.
  const McButton.danger({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.size,
    this.radius,
  }) : _variant = _McButtonVariant.danger;

  EdgeInsets get _effectivePadding {
    if (padding != null) return padding!;
    if (size != null) {
      return switch (size!) {
        McButtonSize.small => const EdgeInsets.symmetric(
          vertical: 6,
          horizontal: 12,
        ),
        McButtonSize.medium => const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 15,
        ),
        McButtonSize.large => const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 20,
        ),
      };
    }
    return switch (_variant) {
      _McButtonVariant.primary => const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      _McButtonVariant.secondary => const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 18,
      ),
      _McButtonVariant.ghost => const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: 16,
      ),
      _McButtonVariant.danger => const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
    };
  }

  double get _effectiveRadius {
    if (radius != null) return radius!;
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

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final disabled = onPressed == null;
    final r = _effectiveRadius;
    final effectivePadding = _effectivePadding;

    final (Color? bg, Color fg) = switch (_variant) {
      _McButtonVariant.primary => (
        disabled ? m.primary.withValues(alpha: 0.45) : m.primary,
        m.primaryForeground,
      ),
      _McButtonVariant.secondary => (
        m.secondary,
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

    final content = DefaultTextStyle(
      style: TextStyle(
        color: fg,
        fontSize: _fontSize,
        fontWeight: FontWeight.w700,
      ),
      child: child,
    );

    Widget padded = Padding(padding: effectivePadding, child: content);
    if (_minHeight > 0) {
      padded = ConstrainedBox(
        constraints: BoxConstraints(minHeight: _minHeight),
        child: Center(widthFactor: 1, child: padded),
      );
    }

    // The fill is painted inside the button so the pressed-state opacity
    // applies to it, and so it can use the smooth corner shape.
    final Widget body = bg == null
        ? padded
        : DecoratedBox(
            decoration: ShapeDecoration(
              color: bg,
              shape: McSmoothCorners.shape(BorderRadius.circular(r)),
            ),
            child: padded,
          );

    final pressedOpacity = _variant == _McButtonVariant.ghost ? 0.45 : 0.68;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      pressedOpacity: pressedOpacity,
      foregroundColor: fg,
      borderRadius: BorderRadius.circular(r),
      onPressed: onPressed,
      child: body,
    );
  }
}

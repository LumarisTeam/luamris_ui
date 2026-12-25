import 'dart:io' show Platform;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'mc_context.dart';
import 'mc_radii.dart';
import 'mc_smooth_corners.dart';

/// How glass surfaces ([McGlass], `McBottomBar`, menus, toasts, dialogs) are
/// drawn.
enum McGlassStyle {
  /// Gaussian blur with a translucent tint. Works everywhere.
  frosted,

  /// Refracting Liquid Glass. Falls back to [frosted] on devices that do not
  /// meet [McGlassTheme.isLiquidSupported].
  liquid,
}

/// Selects the [McGlassStyle] for a subtree.
///
/// Menus, dialogs and toasts are inserted into the root overlay, so place this
/// above the navigator:
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) =>
///       McGlassTheme(style: McGlassStyle.frosted, child: child!),
/// );
/// ```
///
/// Without an ancestor the style is [McGlassStyle.liquid].
class McGlassTheme extends InheritedTheme {
  const McGlassTheme({super.key, required this.style, required super.child});

  /// First iOS version whose own UI uses Liquid Glass.
  static const int _minimumIosVersion = 26;

  static final String _iosVersion =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
      ? Platform.operatingSystemVersion
      : '';

  /// Replaces [isLiquidSupported] in widget tests, where shader filters are
  /// never available.
  @visibleForTesting
  static bool? debugLiquidSupportedOverride;

  final McGlassStyle style;

  /// Whether surfaces at [context] should render Liquid Glass right now.
  static bool isLiquid(BuildContext context) {
    final style = context
        .dependOnInheritedWidgetOfExactType<McGlassTheme>()
        ?.style;
    return style != McGlassStyle.frosted && isLiquidSupported(context);
  }

  /// Requires iOS 26 or later, a renderer with shader filters, and the system
  /// high-contrast setting to be off.
  static bool isLiquidSupported(BuildContext context) =>
      debugLiquidSupportedOverride ??
      meetsRequirements(
        iosVersion: _iosVersion,
        shaderSupported: ImageFilter.isShaderFilterSupported,
        highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
      );

  /// [iosVersion] looks like `Version 26.1 (Build 23B85)`; pass an empty string
  /// on other platforms.
  @visibleForTesting
  static bool meetsRequirements({
    required String iosVersion,
    required bool shaderSupported,
    required bool highContrast,
  }) {
    final major = RegExp(r'\d+').firstMatch(iosVersion)?.group(0);
    return major != null &&
        int.parse(major) >= _minimumIosVersion &&
        shaderSupported &&
        !highContrast;
  }

  /// The style set at [context].
  static McGlassStyle styleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<McGlassTheme>()?.style ??
      McGlassStyle.liquid;

  /// Corner radius `McCard` uses at [context], for surfaces drawn by hand.
  static double cardRadiusOf(BuildContext context) =>
      isLiquid(context) ? McRadii.liquidCard : McRadii.card;

  /// Reads the style at [context] and returns a function that applies it to a
  /// widget built elsewhere, such as in a route or the root overlay.
  static Widget Function(Widget child) capture(BuildContext context) {
    final style = context.getInheritedWidgetOfExactType<McGlassTheme>()?.style;
    return (child) =>
        style == null ? child : McGlassTheme(style: style, child: child);
  }

  @override
  Widget wrap(BuildContext context, Widget child) =>
      McGlassTheme(style: style, child: child);

  @override
  bool updateShouldNotify(McGlassTheme oldWidget) => style != oldWidget.style;
}

/// Tint and frost strength of a Liquid Glass surface.
enum McGlassDensity {
  /// For bars with a few large icons and labels.
  regular(tintOpacity: 0.45, frostOpacity: 0.7),

  /// For surfaces that carry text, such as menus and dialogs.
  thick(tintOpacity: 0.82, frostOpacity: 0.9),

  /// For sheets that hold lists and forms.
  sheet(tintOpacity: 0.88, frostOpacity: 1);

  const McGlassDensity({required this.tintOpacity, required this.frostOpacity});

  final double tintOpacity;
  final double frostOpacity;

  /// Liquid Glass parameters for this density over [tint].
  LiquidGlassSettings settings({
    required Color tint,
    required Brightness brightness,
  }) =>
      (brightness == Brightness.dark
              ? LiquidGlassSettings.ios27Dark
              : LiquidGlassSettings.ios27Light)
          .copyWith(
            glassColor: tint.withValues(alpha: tintOpacity),
            frostOpacity: frostOpacity,
          );
}

/// A rounded glass surface: Liquid Glass where supported, otherwise a blurred
/// translucent panel.
///
/// Use it for controls that float above content. Long-form content, forms and
/// lists should stay on an opaque surface such as `McCard.flat`.
class McGlass extends StatefulWidget {
  const McGlass({
    super.key,
    required this.child,
    required this.radius,
    this.bottomRadius,
    this.color,
    this.side = BorderSide.none,
    this.blurSigma = 18,
    this.smoothCorners = true,
    this.density = McGlassDensity.thick,
    this.brightness,
  });

  final Widget child;

  /// Radius of the corners.
  final double radius;

  /// Radius of the bottom corners when it differs from [radius].
  final double? bottomRadius;

  /// Translucent fill of the frosted panel. Liquid Glass reuses its RGB and
  /// takes the opacity from [density]. Defaults to the card color.
  final Color? color;

  /// Outline of the frosted panel; Liquid Glass draws its own rim.
  final BorderSide side;
  final double blurSigma;

  /// Whether the frosted panel uses squircle corners.
  final bool smoothCorners;
  final McGlassDensity density;

  /// Overrides the theme brightness, e.g. for a toast that is always dark.
  final Brightness? brightness;

  /// Whether [context] sits on a Liquid Glass surface.
  static bool isInside(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_McGlassScope>() != null;

  /// Fill of a neutral control on Liquid Glass.
  ///
  /// It darkens (light) or lightens (dark) whatever shows through, so the
  /// control keeps a visible edge; an opaque near-white fill would not.
  static Color controlFillOf(BuildContext context, {bool pressed = false}) =>
      context.mc.brightness == Brightness.dark
      ? const Color(0xFFFFFFFF).withValues(alpha: pressed ? 0.24 : 0.16)
      : const Color(0xFF000000).withValues(alpha: pressed ? 0.24 : 0.14);

  /// Fill of a neutral control that sits on page content, such as a secondary
  /// button on a card (`secondarySystemFill`).
  static Color contentFillOf(BuildContext context) =>
      context.mc.brightness == Brightness.dark
      ? const Color(0x52787878)
      : const Color(0x29787878);

  /// Fill of a track behind a moving thumb (`tertiarySystemFill`).
  static Color trackFillOf(BuildContext context) =>
      context.mc.brightness == Brightness.dark
      ? const Color(0x3D767676)
      : const Color(0x1F767676);

  @override
  State<McGlass> createState() => _McGlassState();
}

class _McGlassState extends State<McGlass> {
  /// Moves the child between the two trees, so typed text and scroll offsets
  /// survive a style change such as turning on Increase Contrast.
  final GlobalKey _childKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final fill = widget.color ?? m.card.withValues(alpha: 0.7);
    final child = KeyedSubtree(key: _childKey, child: widget.child);

    final bottomRadius = widget.bottomRadius;

    if (McGlassTheme.isLiquid(context)) {
      if (McGlass.isInside(context)) {
        // Glass on glass turns muddy, so a nested surface is a plain fill.
        return DecoratedBox(
          decoration: BoxDecoration(
            color: McGlass.controlFillOf(context),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
          child: child,
        );
      }
      final brightness = widget.brightness ?? m.brightness;
      return GlassTheme(
        // The package picks the shadow from this, not from the app theme.
        data: GlassThemeData.ios27(brightness: brightness),
        child: AdaptiveGlass(
          shape: bottomRadius == null
              ? LiquidRoundedSuperellipse(borderRadius: widget.radius)
              : LiquidVerticalRoundedSuperellipse(
                  topRadius: widget.radius,
                  bottomRadius: bottomRadius,
                ),
          settings: widget.density.settings(tint: fill, brightness: brightness),
          quality: GlassQuality.premium,
          // The glass does not hit-test itself. Without this, taps on empty
          // parts of a dialog would reach the barrier and dismiss it.
          child: MetaData(
            behavior: HitTestBehavior.opaque,
            child: _McGlassScope(child: child),
          ),
        ),
      );
    }

    final borderRadius = BorderRadius.vertical(
      top: Radius.circular(widget.radius),
      bottom: Radius.circular(bottomRadius ?? widget.radius),
    );
    final side = widget.side;
    final filter = ImageFilter.blur(
      sigmaX: widget.blurSigma,
      sigmaY: widget.blurSigma,
    );
    if (widget.smoothCorners) {
      return McSmoothCorners.clip(
        borderRadius: borderRadius,
        side: side,
        child: BackdropFilter(
          filter: filter,
          child: ColoredBox(color: fill, child: child),
        ),
      );
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: filter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: borderRadius,
            border: side.style == BorderStyle.none
                ? null
                : Border.fromBorderSide(side),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _McGlassScope extends InheritedWidget {
  const _McGlassScope({required super.child});

  @override
  bool updateShouldNotify(_McGlassScope oldWidget) => false;
}

/// Fades a subtree that contains [McGlass] in or out.
///
/// Liquid Glass drops its blur under a partial [Opacity], so a
/// [FadeTransition] would show it see-through until the last frame. This fades
/// the glass itself instead, and stays a [FadeTransition] for frosted panels.
class McGlassFadeTransition extends StatelessWidget {
  const McGlassFadeTransition({
    super.key,
    required this.opacity,
    required this.child,
  });

  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) => McGlassTheme.isLiquid(context)
      ? GlassMaterializeTransition(
          animation: opacity,
          scaleFrom: 1,
          contentSigma: 0,
          child: child,
        )
      : FadeTransition(opacity: opacity, child: child);
}

import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/mc_colors.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import '../theme/mc_scroll_edge.dart';

/// Frosted background of a top bar.
class McFrostedBar extends StatelessWidget {
  const McFrostedBar({
    super.key,
    this.child,
    this.backgroundColor,
    this.blurSigma = defaultBlurSigma,
    this.showTopBorder = false,
    this.showBottomBorder = false,
    this.borderColor,
  });

  static const double defaultBlurSigma = 20.0;
  static const double _lightAlpha = 0.78;
  static const double _darkAlpha = 0.78;

  final Widget? child;
  final Color? backgroundColor;
  final double blurSigma;
  final bool showTopBorder;
  final bool showBottomBorder;
  final Color? borderColor;

  /// Default tint: the page background in light mode. Dark mode uses the card
  /// color, slightly above black, like `systemChromeMaterialDark`.
  static Color resolveBackgroundColor(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final McColors colors = context.mc.colors;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color baseColor = isDark
        ? colors.card
        : theme.scaffoldBackgroundColor;
    return baseColor.withValues(alpha: isDark ? _darkAlpha : _lightAlpha);
  }

  @override
  Widget build(BuildContext context) {
    final McColors colors = context.mc.colors;
    final Color resolvedBackground =
        backgroundColor ?? resolveBackgroundColor(context);
    final Color resolvedBorder = borderColor ?? colors.separator;
    final BorderSide hairline = BorderSide(color: resolvedBorder, width: 0.5);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: resolvedBackground,
            border: (showTopBorder || showBottomBorder)
                ? Border(
                    top: showTopBorder ? hairline : BorderSide.none,
                    bottom: showBottomBorder ? hairline : BorderSide.none,
                  )
                : null,
          ),
          child: child ?? const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Progressive blur over the status bar, for pages without a fixed app bar
/// whose content scrolls right under the clock.
///
/// With Liquid Glass it is a [McScrollEdge]; otherwise bands of blur and a
/// gradient of the page color. Both are absent until content scrolls under the
/// status bar. Several lists that are kept alive each need their own; see
/// [McScrollEdge].
class McStatusBarBlur extends StatelessWidget {
  const McStatusBarBlur({
    super.key,
    this.height,
    this.extraExtent = defaultExtraExtent,
    this.tintColor,
  });

  /// Extra height below the status bar for the fade.
  static const double defaultExtraExtent = 28.0;

  /// Height share and blur radius of the bands, from the top down.
  ///
  /// The bands share one backdrop read, so they must not overlap: each one
  /// blurs the page itself, not the result of another band.
  static const List<({int flex, double sigma})> _blurBands = [
    (flex: 34, sigma: 10.2),
    (flex: 16, sigma: 7.4),
    (flex: 16, sigma: 5.0),
    (flex: 16, sigma: 2.9),
    (flex: 18, sigma: 1.5),
  ];

  final double? height;
  final double extraExtent;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.paddingOf(context).top;
    final double resolvedHeight =
        height ?? (topPadding > 0 ? topPadding + extraExtent : 0);

    if (resolvedHeight <= 0) {
      return const SizedBox.shrink();
    }

    final Color tint = tintColor ?? Theme.of(context).scaffoldBackgroundColor;

    // Both styles share one McScrollEdge, so the scroll state survives a style
    // change. Liquid Glass covers only the status bar: a header that scrolls
    // with the content would otherwise be blurred at rest.
    return IgnorePointer(
      child: SizedBox(
        height: McGlassTheme.isLiquid(context)
            ? height ?? topPadding
            : resolvedHeight,
        width: double.infinity,
        // Outside of the fade, because every new group gets a new key.
        child: BackdropGroup(
          child: McScrollEdge(
            color: tint,
            fallbackBuilder: (context, t) => _buildFrosted(tint, t),
          ),
        ),
      ),
    );
  }

  Widget _buildFrosted(Color tint, double t) => Stack(
    fit: StackFit.expand,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final band in _blurBands)
            Expanded(
              flex: band.flex,
              child: ClipRect(
                child: BackdropFilter.grouped(
                  filter: ImageFilter.blur(
                    sigmaX: band.sigma * t,
                    sigmaY: band.sigma * t,
                  ),
                  child: const ColoredBox(color: Colors.transparent),
                ),
              ),
            ),
        ],
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.45, 0.78, 1.0],
            colors: [
              tint.withValues(alpha: 0.86 * t),
              tint.withValues(alpha: 0.62 * t),
              tint.withValues(alpha: 0.22 * t),
              tint.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    ],
  );
}

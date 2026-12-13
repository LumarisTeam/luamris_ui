import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../motion/mc_animated_button.dart';
import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';
import 'mc_event_tile.dart';
import 'mc_list_tile.dart';

// =============================================================================
// McCard — unified card with named constructors per variant
// =============================================================================

enum _McCardVariant { glass, elevated, flat, grouped }

/// A single card class covering glass, elevated, flat, and grouped styles via
/// named constructors. All variants support an optional [onPressed] for tap
/// handling.
///
/// ```dart
/// McCard.glass(child: ...);
/// McCard.elevated(onPressed: () {}, child: ...);
/// McCard.flat(child: ...);
/// McCard.grouped(child: Column(children: [McListTile(...), ...]));
/// ```
class McCard extends StatelessWidget {
  final _McCardVariant _variant;
  final Widget child;
  final VoidCallback? onPressed;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? radius;

  /// Glass-morphism card with backdrop blur.
  const McCard.glass({
    super.key,
    required this.child,
    this.onPressed,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.radius,
  }) : _variant = _McCardVariant.glass;

  /// Elevated card with border and shadow. Tap-able via [onPressed].
  const McCard.elevated({
    super.key,
    required this.child,
    this.onPressed,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.radius,
  }) : _variant = _McCardVariant.elevated;

  /// Flat card with border, no shadow. Tap-able via [onPressed].
  const McCard.flat({
    super.key,
    required this.child,
    this.onPressed,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.radius,
  }) : _variant = _McCardVariant.flat;

  /// Zero-padding surface for grouped rows (iOS inset-grouped style).
  ///
  /// Use with [McListTile] to build settings-style groups. The card clips its
  /// children to the rounded shape, so selected row fills follow the corners.
  const McCard.grouped({
    super.key,
    required this.child,
    this.onPressed,
    this.margin,
    this.radius,
  }) : padding = EdgeInsets.zero,
       _variant = _McCardVariant.grouped;

  /// Convenience grouped card that lays out [children] vertically with HIG
  /// 0.5pt hairline dividers aligned to each row's text start.
  ///
  /// When [dividerIndent] is omitted, [McListTile] rows with a `leading`
  /// widget automatically indent by [McSpacing.listDividerIndentWithLeading]
  /// (56pt), and rows without a leading widget indent by
  /// [McSpacing.listDividerIndent] (16pt).
  factory McCard.groupedList({
    Key? key,
    required List<Widget> children,
    double? dividerIndent,
    EdgeInsets? margin,
    double? radius,
  }) {
    return McCard.grouped(
      key: key,
      margin: margin,
      radius: radius,
      child: _McGroupedListBody(
        dividerIndent: dividerIndent,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final r = radius ?? McRadii.card;
    final borderRadius = BorderRadius.circular(r);
    final p = padding ?? const EdgeInsets.all(18);

    final hairline = BorderSide(
      color: m.separator.withValues(alpha: 0.1),
      width: 0.5,
    );

    final Widget card;
    switch (_variant) {
      case _McCardVariant.glass:
        final side = BorderSide(
          color: m.border.withValues(alpha: 0.3),
          width: 0.5,
        );
        card = McSmoothCorners.clip(
          borderRadius: borderRadius,
          side: side,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: ColoredBox(
              color: m.card.withValues(alpha: 0.7),
              child: Padding(padding: p, child: child),
            ),
          ),
        );
      case _McCardVariant.elevated:
        card = DecoratedBox(
          decoration: ShapeDecoration(
            color: m.card,
            shape: McSmoothCorners.shape(borderRadius, side: hairline),
            shadows: m.cardShadow,
          ),
          child: Padding(padding: p, child: child),
        );
      case _McCardVariant.flat:
        card = DecoratedBox(
          decoration: ShapeDecoration(
            color: m.card,
            shape: McSmoothCorners.shape(borderRadius, side: hairline),
          ),
          child: Padding(padding: p, child: child),
        );
      case _McCardVariant.grouped:
        final shape = McSmoothCorners.shape(borderRadius, side: hairline);
        card = DecoratedBox(
          decoration: ShapeDecoration(
            color: m.card,
            shape: shape,
            shadows: m.cardShadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            clipBehavior: Clip.antiAlias,
            // The border is already painted by the [ShapeDecoration] above.
            // Material repaints its shape's border as a foreground painter,
            // so passing the bordered shape here draws the hairline twice and
            // turns 10% alpha into ~19% — use a side-less shape for clipping,
            // keeping the same smoothness so the silhouette matches.
            shape: McSmoothCorners.shape(
              borderRadius,
              smoothness: shape.smoothness,
            ),
            child: child,
          ),
        );
    }

    final sized = SizedBox(width: double.infinity, child: card);
    final Widget result = onPressed == null
        ? sized
        : McAnimatedButton(
            onTap: onPressed,
            scaleOnPress: 0.985,
            opacityOnPress: 0.92,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: m.cardForeground),
              child: sized,
            ),
          );

    return margin == null ? result : Padding(padding: margin!, child: result);
  }
}

class _McGroupedListBody extends StatelessWidget {
  const _McGroupedListBody({required this.children, this.dividerIndent});

  final List<Widget> children;
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      final item = children[i];
      rows.add(item);
      if (i < children.length - 1) {
        final next = children[i + 1];
        final isEventTile = item is McEventTile || next is McEventTile;
        final hasLeading =
            (item is McListTile && item.leading != null) ||
            (next is McListTile && next.leading != null);
        final indent =
            dividerIndent ??
            (isEventTile
                ? 37.0
                : hasLeading
                ? McSpacing.listDividerIndentWithLeading
                : McSpacing.listDividerIndent);
        rows.add(
          Divider(
            height: 0.5,
            thickness: 0.5,
            indent: indent,
            color: m.separator.withValues(alpha: 0.2),
          ),
        );
      }
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

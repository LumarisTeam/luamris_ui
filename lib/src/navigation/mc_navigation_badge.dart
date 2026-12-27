import 'package:cupertino_ui/cupertino_ui.dart';

import '../theme/mc_context.dart';

/// Draws the badge of a navigation item over the top end corner of [child],
/// without changing the size of [child].
///
/// The badge is silent: hosts announce [navigationSemanticLabel] instead.
class McNavigationBadge extends StatelessWidget {
  const McNavigationBadge({
    super.key,
    required this.badge,
    required this.child,
  });

  /// Null draws nothing, an empty string a dot, other text a capsule.
  final String? badge;
  final Widget child;

  static const double _dotSize = 8;
  static const double _capsuleHeight = 16;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (badge != null)
          Positioned.fill(
            child: CustomSingleChildLayout(
              delegate: _BadgeLayout(
                isDot: badge.isEmpty,
                textDirection: Directionality.of(context),
              ),
              child: ExcludeSemantics(
                child: badge.isEmpty
                    ? _buildDot(context)
                    : _buildCapsule(context, badge),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDot(BuildContext context) => Container(
    width: _dotSize,
    height: _dotSize,
    decoration: BoxDecoration(
      color: context.mc.destructive,
      shape: BoxShape.circle,
    ),
  );

  Widget _buildCapsule(BuildContext context, String text) => Container(
    constraints: const BoxConstraints(
      minWidth: _capsuleHeight,
      minHeight: _capsuleHeight,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 4),
    decoration: context.mc.pillDecoration(background: context.mc.destructive),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      // The icon does not grow with the text, so neither may its badge.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: context.mc.onAccent,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    ),
  );
}

/// What a screen reader says for a navigation item: the label, followed by
/// [badgeSemanticLabel] or else the text of the badge.
String navigationSemanticLabel({
  required String label,
  required String? badge,
  required String? badgeSemanticLabel,
}) {
  if (badge == null) return label;
  final spoken = badgeSemanticLabel ?? badge;
  // The separator Flutter uses when it merges labels.
  return spoken.isEmpty ? label : '$label\n$spoken';
}

class _BadgeLayout extends SingleChildLayoutDelegate {
  const _BadgeLayout({required this.isDot, required this.textDirection});

  /// Keeps longer text clear of the icon of the next item.
  static const double _maxWidth = 40;

  final bool isDot;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints(maxWidth: _maxWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    // Wide capsules grow away from the icon instead of covering it.
    final start = size.width - (isDot ? 5 : 10);
    return Offset(
      textDirection == TextDirection.ltr
          ? start
          : size.width - start - childSize.width,
      isDot ? -2 : -5,
    );
  }

  @override
  bool shouldRelayout(_BadgeLayout oldDelegate) =>
      isDot != oldDelegate.isDot || textDirection != oldDelegate.textDirection;
}

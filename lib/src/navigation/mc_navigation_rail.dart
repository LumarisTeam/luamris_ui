import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_animated_button.dart';
import '../motion/mc_haptics.dart';
import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';
import 'mc_bottom_bar.dart';
import 'mc_navigation_badge.dart';

/// Narrow vertical navigation for tablets, the counterpart of [McBottomBar].
///
/// Both take the same items and callback, so a host can switch by width:
///
/// ```dart
/// Row(
///   children: [
///     McNavigationRail(
///       items: items,
///       selectedIndex: shell.currentIndex,
///       onItemSelected: (index) => shell.goBranch(
///         index,
///         initialLocation: index == shell.currentIndex,
///       ),
///     ),
///     Expanded(
///       child: MediaQuery.removePadding(
///         context: context,
///         removeLeft: true, // removeRight in right-to-left layouts
///         child: shell,
///       ),
///     ),
///   ],
/// )
/// ```
///
/// The rail needs a bounded height. It covers the safe area on the leading side,
/// so remove that padding for the page next to it, as above.
class McNavigationRail extends StatelessWidget {
  const McNavigationRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
    this.leading,
    this.trailing,
    this.width = 88,
    this.enableHaptics = true,
  }) : assert(
         items.length >= 2,
         'McNavigationRail requires at least two items.',
       ),
       assert(
         selectedIndex >= -1 && selectedIndex < items.length,
         'selectedIndex out of range.',
       ),
       assert(
         width >= McSpacing.minTouchTarget + 2 * _margin,
         'width leaves no room for a 44pt touch target.',
       );

  static const double _margin = McSpacing.xs;

  final List<McBottomBarItem> items;

  /// Use -1 when the current page is not one of [items].
  final int selectedIndex;

  /// Called for every tap, including taps on the selected item, so the host can
  /// scroll to top or pop to the root.
  final ValueChanged<int> onItemSelected;

  /// Above the items, such as a logo.
  final Widget? leading;

  /// At the bottom edge, or after the items when the rail has to scroll.
  final Widget? trailing;

  /// Width without the safe area on the leading side.
  final double width;
  final bool enableHaptics;

  void _handleSelect(int index) {
    if (enableHaptics && index != selectedIndex) McHaptics.selection();
    onItemSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final safeArea = MediaQuery.paddingOf(context);

    return SizedBox(
      width: width + (isLtr ? safeArea.left : safeArea.right),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: m.groupedBackground,
          border: BorderDirectional(
            end: BorderSide(color: m.separator, width: 0.5),
          ),
        ),
        child: SafeArea(
          left: isLtr,
          right: !isLtr,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              // The page keeps the primary controller for tap-to-top.
              primary: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildItems(),
                    if (trailing != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          _margin,
                          0,
                          _margin,
                          McSpacing.sm,
                        ),
                        child: trailing,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItems() => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: McSpacing.sm,
      horizontal: _margin,
    ),
    child: Column(
      spacing: McSpacing.xs,
      children: [
        ?leading,
        for (final (index, item) in items.indexed)
          _RailItem(
            item: item,
            selected: index == selectedIndex,
            onTap: () => _handleSelect(index),
          ),
      ],
    ),
  );
}

class _RailItem extends StatefulWidget {
  const _RailItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final McBottomBarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_RailItem> createState() => _RailItemState();
}

class _RailItemState extends State<_RailItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final item = widget.item;
    final color = widget.selected ? m.primary : m.secondaryLabel;

    // One node: McAnimatedButton adds the button, tap and focus semantics.
    return MergeSemantics(
      child: Semantics(
        label: navigationSemanticLabel(
          label: item.label,
          badge: item.badge,
          badgeSemanticLabel: item.badgeSemanticLabel,
        ),
        selected: widget.selected,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: McAnimatedButton(
            onTap: widget.onTap,
            child: ExcludeSemantics(
              child: AnimatedContainer(
                duration: McMotion.reduceMotionOf(context)
                    ? Duration.zero
                    : McMotion.fast,
                curve: McMotion.curveM,
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(
                  vertical: McSpacing.xs,
                  horizontal: McSpacing.xxs,
                ),
                decoration: ShapeDecoration(
                  color: widget.selected
                      ? m.primary.withValues(alpha: 0.12)
                      : _hovered
                      ? m.selectionFill
                      : m.selectionFill.withValues(alpha: 0),
                  shape: McSmoothCorners.shape(McRadii.navigationBorder),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 5,
                  children: [
                    IconTheme(
                      data: IconThemeData(color: color, size: 24),
                      child: McNavigationBadge(
                        badge: item.badge,
                        child: widget.selected ? item.selectedIcon : item.icon,
                      ),
                    ),
                    // Shrink long labels instead of cutting them.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          color: color,
                          fontWeight: widget.selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

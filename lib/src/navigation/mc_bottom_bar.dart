import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/mc_haptics.dart';
import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import 'mc_navigation_badge.dart';

/// An entry of [McBottomBar] and `McNavigationRail`.
///
/// ```dart
/// McBottomBarItem(
///   icon: const Icon(CupertinoIcons.bell),
///   selectedIcon: const Icon(CupertinoIcons.bell_fill),
///   label: '通知',
///   badge: unread > 0 ? '$unread' : null,
///   badgeSemanticLabel: '$unread 条未读',
/// )
/// ```
class McBottomBarItem {
  const McBottomBarItem({
    required this.icon,
    required this.label,
    Widget? selectedIcon,
    this.badge,
    this.badgeSemanticLabel,
  }) : selectedIcon = selectedIcon ?? icon;

  final Widget icon;
  final Widget selectedIcon;
  final String label;

  /// Drawn at the top end corner of the icon: an empty string as a dot, other
  /// text in a small capsule. Keep it short, such as `99+`.
  final String? badge;

  /// Spoken after [label] instead of the text of [badge]. A dot without it is
  /// silent. Ignored while [badge] is null.
  final String? badgeSemanticLabel;
}

/// Tab bar for phones.
///
/// With Liquid Glass it is a floating capsule. Otherwise it is the classic
/// full-width frosted bar that reaches the bottom edge of the screen.
///
/// Use it as `Scaffold.bottomNavigationBar` with `extendBody: true`, so content
/// scrolls behind the bar. Pages read the space to keep clear
/// from `MediaQuery.paddingOf(context).bottom`.
class McBottomBar extends StatelessWidget {
  const McBottomBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
    this.enableHaptics = true,
  }) : assert(items.length >= 2, 'McBottomBar requires at least two items.'),
       assert(
         selectedIndex >= 0 && selectedIndex < items.length,
         'selectedIndex out of range.',
       );

  /// Height of the capsule.
  static const double height = 62;
  static const double horizontalMargin = 21;

  static const double _bottomMargin = 20;
  static const double _iconSize = 24;

  final List<McBottomBarItem> items;
  final int selectedIndex;

  /// Called for every tap, including taps on the selected item, so the host can
  /// scroll to top or pop to the root. Dragging the Liquid Glass indicator calls
  /// it when the selection changes.
  final ValueChanged<int> onItemSelected;
  final bool enableHaptics;

  /// `McColors.primary`, but deeper (light) or brighter (dark) on the
  /// translucent capsule, so small labels stay readable.
  static Color selectedColorOf(BuildContext context) {
    final m = context.mc;
    if (!McGlassTheme.isLiquid(context)) return m.primary;
    return m.brightness == Brightness.dark
        ? Color.lerp(m.primary, const Color(0xFFFFFFFF), 0.4)!
        : Color.lerp(m.primary, const Color(0xFF000000), 0.3)!;
  }

  static Color unselectedColorOf(BuildContext context) {
    final m = context.mc;
    if (McGlassTheme.isLiquid(context)) return m.foreground;
    return m.brightness == Brightness.dark
        ? m.secondaryLabel
        : const Color(0xFF666666);
  }

  /// Gap between the capsule and the bottom edge of the screen.
  ///
  /// 20pt clears the iOS home indicator and the Android gesture handle.
  /// Android three-button navigation is taller, so the bar moves above it.
  static double bottomMarginOf(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    return inset > 34 ? inset + 8 : _bottomMargin;
  }

  void _handleSelect(int index) {
    if (enableHaptics && index != selectedIndex) McHaptics.selection();
    onItemSelected(index);
  }

  @override
  Widget build(BuildContext context) => McGlassTheme.isLiquid(context)
      ? _LiquidBottomBar(
          items: items,
          selectedIndex: selectedIndex,
          onItemSelected: _handleSelect,
        )
      : _buildFrosted(context);

  Widget _buildFrosted(BuildContext context) {
    final m = context.mc;
    return McGlass(
      radius: 0,
      smoothCorners: false,
      blurSigma: 20,
      color: (m.brightness == Brightness.dark ? m.card : m.groupedBackground)
          .withValues(alpha: 0.78),
      // The home indicator inset belongs to the bar's background.
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (index, item) in items.indexed)
              Expanded(
                child: _BottomBarTab(
                  item: item,
                  selected: index == selectedIndex,
                  onTap: () => _handleSelect(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LiquidBottomBar extends StatefulWidget {
  const _LiquidBottomBar({
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final List<McBottomBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  @override
  State<_LiquidBottomBar> createState() => _LiquidBottomBarState();
}

class _LiquidBottomBarState extends State<_LiquidBottomBar> {
  // GlassTabBar reports a tab when a press is held and again when a drag ends.
  // During a touch, report each change once, and report the selected tab again
  // only for a plain tap: hosts treat that as "return to the root page".
  int? _pointer;
  Offset _downPosition = Offset.zero;
  bool _moved = false;
  int _current = 0;
  bool _changed = false;
  bool _tappedCurrent = false;

  void _onPointerDown(PointerDownEvent event) {
    if (_pointer != null) return;
    _pointer = event.pointer;
    _downPosition = event.position;
    _moved = false;
    _current = widget.selectedIndex;
    _changed = false;
    _tappedCurrent = false;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer == _pointer &&
        (event.position - _downPosition).distance > kTouchSlop) {
      _moved = true;
    }
  }

  void _onPointerEnd(PointerEvent event) {
    if (event.pointer != _pointer) return;
    final cancelled = event is PointerCancelEvent;
    // The bar's own recognizers handle this event after the listener does.
    scheduleMicrotask(() {
      _pointer = null;
      if (mounted && _tappedCurrent && !_changed && !_moved && !cancelled) {
        widget.onItemSelected(_current);
      }
    });
  }

  void _onTabSelected(int index) {
    if (_pointer == null) {
      // Activated by assistive technology.
      widget.onItemSelected(index);
    } else if (index != _current) {
      _current = index;
      _changed = true;
      widget.onItemSelected(index);
    } else {
      _tappedCurrent = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final selectedColor = McBottomBar.selectedColorOf(context);
    final unselectedColor = McBottomBar.unselectedColorOf(context);

    return Padding(
      // GlassTabBar uses verticalPadding both above and below the capsule.
      padding: EdgeInsets.only(
        bottom: McBottomBar.bottomMarginOf(context) - McBottomBar._bottomMargin,
      ),
      // The bar has a fixed height and scales icon and label down together, so
      // larger text would shrink the icons.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Listener(
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerEnd,
          onPointerCancel: _onPointerEnd,
          child: GlassTheme(
            data: GlassThemeData.ios27(brightness: m.brightness),
            child: GlassTabBar.bottom(
              barHeight: McBottomBar.height,
              horizontalPadding: McBottomBar.horizontalMargin,
              verticalPadding: McBottomBar._bottomMargin,
              iconSize: McBottomBar._iconSize,
              quality: GlassQuality.premium,
              settings: McGlassDensity.regular.settings(
                tint: m.brightness == Brightness.dark
                    ? m.secondary
                    : m.groupedBackground,
                brightness: m.brightness,
              ),
              selectedIndex: widget.selectedIndex,
              onTabSelected: _onTabSelected,
              selectedIconColor: selectedColor,
              selectedLabelColor: selectedColor,
              unselectedIconColor: unselectedColor,
              unselectedLabelColor: unselectedColor,
              tabs: [
                for (final item in widget.items)
                  GlassTab(
                    icon: McNavigationBadge(
                      badge: item.badge,
                      child: item.icon,
                    ),
                    activeIcon: McNavigationBadge(
                      badge: item.badge,
                      child: item.selectedIcon,
                    ),
                    label: item.label,
                    // GlassTab excludes the icon and the label from semantics.
                    semanticLabel: navigationSemanticLabel(
                      label: item.label,
                      badge: item.badge,
                      badgeSemanticLabel: item.badgeSemanticLabel,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBarTab extends StatefulWidget {
  const _BottomBarTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final McBottomBarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_BottomBarTab> createState() => _BottomBarTabState();
}

class _BottomBarTabState extends State<_BottomBarTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    duration: const Duration(milliseconds: 100),
    vsync: this,
  );

  void _release() =>
      _press.animateBack(0, curve: const Cubic(0.23, 1, 0.32, 1));

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? McBottomBar.selectedColorOf(context)
        : McBottomBar.unselectedColorOf(context);
    final reduceMotion = McMotion.reduceMotionOf(context);

    return Semantics(
      label: navigationSemanticLabel(
        label: widget.item.label,
        badge: widget.item.badge,
        badgeSemanticLabel: widget.item.badgeSemanticLabel,
      ),
      button: true,
      selected: widget.selected,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press.value = 1,
        onTapUp: (_) => _release(),
        onTapCancel: _release,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _press,
          builder: (context, child) => reduceMotion
              ? Opacity(opacity: 1 - 0.12 * _press.value, child: child)
              : Transform.scale(scale: 1 - 0.03 * _press.value, child: child),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTheme(
                  data: IconThemeData(color: color, size: 26),
                  child: McNavigationBadge(
                    badge: widget.item.badge,
                    child: widget.selected
                        ? widget.item.selectedIcon
                        : widget.item.icon,
                  ),
                ),
                const SizedBox(height: 6),
                DefaultTextStyle(
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    color: color,
                    fontWeight: FontWeight.w400,
                    decoration: TextDecoration.none,
                  ),
                  // Shrink long labels (e.g. French) instead of cutting them.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(widget.item.label, maxLines: 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

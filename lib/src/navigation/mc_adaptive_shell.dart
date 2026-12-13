import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_haptics.dart';
import '../responsive/mc_responsive.dart';
import '../theme/mc_context.dart';
import '../theme/mc_spacing.dart';
import 'mc_sidebar.dart';
import 'mc_sidebar_shell.dart';

/// Adaptive Apple HIG navigation shell that switches layout based on size
/// class (`McBreakpoints.tablet`, 768pt):
///
/// - **Compact (`width < 768`)**: renders an iOS translucent bottom
///   [CupertinoTabBar] (`50pt` height) with preserved per-tab state via
///   [IndexedStack].
/// - **Regular (`width >= 768`)**: renders a resizable macOS/iPadOS
///   [McSidebarShell] with [McSidebar] and optional [toolbar].
class McAdaptiveNavigationShell extends StatelessWidget {
  const McAdaptiveNavigationShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.pages,
    this.toolbar,
    this.sidebarController,
    this.sidebarTop,
    this.sidebarBottom,
    this.isWindowFocused = true,
    this.initialSidebarWidth = 220,
    this.minSidebarWidth = 180,
    this.maxSidebarWidth = 280,
    this.enableHaptics = true,
  }) : assert(
         destinations.length >= 2,
         'McAdaptiveNavigationShell requires at least two destinations.',
       ),
       assert(
         destinations.length == pages.length,
         'destinations and pages must have the same length.',
       ),
       assert(
         selectedIndex >= 0 && selectedIndex < destinations.length,
         'selectedIndex out of range.',
       );

  final List<McSidebarDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<Widget> pages;
  final PreferredSizeWidget? toolbar;
  final McSidebarController? sidebarController;
  final Widget? sidebarTop;
  final Widget? sidebarBottom;
  final bool isWindowFocused;
  final double initialSidebarWidth;
  final double minSidebarWidth;
  final double maxSidebarWidth;
  final bool enableHaptics;

  void _handleSelect(int index) {
    if (index == selectedIndex) return;
    if (enableHaptics) McHaptics.selection();
    onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final body = IndexedStack(index: selectedIndex, children: pages);

    if (McResponsive.isPhone(context)) {
      return CupertinoPageScaffold(
        backgroundColor: m.groupedBackground,
        child: Column(
          children: [
            Expanded(child: body),
            CupertinoTabBar(
              currentIndex: selectedIndex,
              onTap: _handleSelect,
              height: McSpacing.tabBarHeight,
              backgroundColor: m.surfaceRaised.withValues(alpha: 0.9),
              activeColor: m.primary,
              inactiveColor: m.secondaryLabel,
              border: Border(
                top: BorderSide(
                  color: m.border.withValues(alpha: 0.35),
                  width: 0.35,
                ),
              ),
              items: [
                for (final dest in destinations)
                  BottomNavigationBarItem(
                    icon: Icon(dest.icon),
                    activeIcon: Icon(dest.selectedIcon),
                    label: dest.label,
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return McSidebarShell(
      controller: sidebarController,
      toolbar: toolbar,
      initialWidth: initialSidebarWidth,
      minWidth: minSidebarWidth,
      maxWidth: maxSidebarWidth,
      sidebar: McSidebar(
        items: destinations,
        selectedIndex: selectedIndex,
        onItemSelected: _handleSelect,
        isWindowFocused: isWindowFocused,
        top: sidebarTop,
        bottom: sidebarBottom,
      ),
      child: body,
    );
  }
}

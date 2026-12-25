import 'package:material_ui/material_ui.dart';

import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';

/// Tabs below an app bar: a capsule marks the selected one with Liquid Glass, an
/// underline otherwise.
class McTabBar extends StatelessWidget {
  const McTabBar({super.key, required this.controller, required this.labels});

  final TabController? controller;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    if (!McGlassTheme.isLiquid(context)) {
      return TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        tabs: [for (final label in labels) Tab(text: label)],
      );
    }
    final m = context.mc;
    return TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
      dividerHeight: 0,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: ShapeDecoration(
        color: McGlass.contentFillOf(context),
        shape: const StadiumBorder(),
      ),
      splashFactory: NoSplash.splashFactory,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      labelColor: m.foreground,
      unselectedLabelColor: m.secondaryLabel,
      labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      unselectedLabelStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      tabs: [for (final label in labels) Tab(text: label, height: 36)],
    );
  }
}

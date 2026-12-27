import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import '../utils/material_strings.dart';

/// Tabs below an app bar: a capsule marks the selected one with Liquid Glass, an
/// underline otherwise.
///
/// The default constructor follows a [TabController]. Use [McTabBar.controlled]
/// when the selection lives in the state of the app:
///
/// ```dart
/// McTabBar.controlled(
///   labels: [for (final tag in tags) tag.name],
///   selectedIndex: _index,
///   onSelected: (index) => setState(() => _index = index),
///   trailing: isLoading ? const CupertinoActivityIndicator() : null,
/// )
/// ```
class McTabBar extends StatelessWidget {
  const McTabBar({super.key, required this.controller, required this.labels})
    : selectedIndex = null,
      onSelected = null,
      trailing = null;

  /// Tabs without a controller. The bar shows [selectedIndex] only: it does not
  /// move until the parent rebuilds it with another index.
  ///
  /// [labels] may change at any time, also in number, as long as
  /// [selectedIndex] stays in range. While they are empty it is ignored. Long
  /// labels fade out at 160pt.
  const McTabBar.controlled({
    super.key,
    required this.labels,
    required int this.selectedIndex,
    required ValueChanged<int> this.onSelected,
    this.trailing,
  }) : controller = null;

  final TabController? controller;
  final List<String> labels;

  /// Null for a bar with a [controller].
  final int? selectedIndex;

  /// Called for every tap, including taps on the selected tab.
  final ValueChanged<int>? onSelected;

  /// Scrolls after the last tab, such as a spinner or a retry button. Limited to
  /// the height of the bar.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    if (onSelected == null) {
      return withMaterialStrings(
        context,
        _buildTabBar(
          context,
          controller: controller,
          isScrollable: true,
          tabs: [for (final label in labels) _buildTab(context, label)],
        ),
      );
    }
    return withMaterialStrings(
      context,
      _ControlledTabBar(
        labels: labels,
        selectedIndex: selectedIndex!,
        onSelected: onSelected,
        trailing: trailing,
      ),
    );
  }

  static Widget _buildTab(BuildContext context, String label) =>
      Tab(text: label, height: McGlassTheme.isLiquid(context) ? 36 : null);

  static Widget _buildTabBar(
    BuildContext context, {
    required TabController? controller,
    required bool isScrollable,
    required List<Widget> tabs,
    ValueChanged<int>? onTap,
  }) {
    if (!McGlassTheme.isLiquid(context)) {
      return TabBar(
        controller: controller,
        isScrollable: isScrollable,
        tabAlignment: TabAlignment.center,
        dividerHeight: isScrollable ? null : 0,
        onTap: onTap,
        tabs: tabs,
      );
    }
    final m = context.mc;
    return TabBar(
      controller: controller,
      isScrollable: isScrollable,
      tabAlignment: TabAlignment.center,
      // The space around the capsule belongs to the tabs, so that they are
      // tall enough to hit.
      padding: const EdgeInsets.symmetric(horizontal: 12),
      labelPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      indicatorPadding: const EdgeInsets.symmetric(vertical: 4),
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
      onTap: onTap,
      tabs: tabs,
    );
  }
}

class _ControlledTabBar extends StatefulWidget {
  const _ControlledTabBar({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    required this.trailing,
  }) : assert(
         labels.length == 0 ||
             (selectedIndex >= 0 && selectedIndex < labels.length),
         'selectedIndex out of range.',
       );

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? trailing;

  @override
  State<_ControlledTabBar> createState() => _ControlledTabBarState();
}

class _ControlledTabBarState extends State<_ControlledTabBar>
    with TickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _selectedKey = GlobalKey();
  late _SelectionController _controller = _createController();

  _SelectionController _createController() => _SelectionController(
    length: widget.labels.length,
    initialIndex: widget.labels.isEmpty ? 0 : widget.selectedIndex,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _revealSelected(animate: false);
  }

  @override
  void didUpdateWidget(_ControlledTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final animate = !McMotion.reduceMotionOf(context);
    final labelsChanged = !listEquals(widget.labels, oldWidget.labels);
    if (widget.labels.length != _controller.length) {
      // TabBar expects the replaced controller to be disposed.
      _controller.dispose();
      _controller = _createController();
    } else if (widget.labels.isNotEmpty) {
      _controller.select(widget.selectedIndex, animate: animate);
    }
    if (labelsChanged || widget.selectedIndex != oldWidget.selectedIndex) {
      _revealSelected(animate: animate);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _revealSelected({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tab = _selectedKey.currentContext?.findRenderObject();
      if (!mounted || tab == null || !_scroll.hasClients) return;
      // Not Scrollable.ensureVisible, which would scroll the page as well.
      _scroll.position.ensureVisible(
        tab,
        alignment: 0.5,
        duration: animate ? kTabScrollDuration : Duration.zero,
        curve: Curves.ease,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = McGlassTheme.isLiquid(context) ? 46.0 : kTextTabBarHeight;
    return SizedBox(
      height: height,
      // The height is fixed, so labels grow only so far.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.6,
        child: Align(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(overscroll: false, scrollbars: false),
            child: SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Scrolls here instead of in TabBar to include the trailing
                  // widget.
                  McTabBar._buildTabBar(
                    context,
                    controller: _controller,
                    isScrollable: false,
                    onTap: widget.onSelected,
                    tabs: [
                      for (final (index, label) in widget.labels.indexed)
                        KeyedSubtree(
                          key: index == widget.selectedIndex
                              ? _selectedKey
                              : null,
                          child: Semantics(
                            button: true,
                            child: ConstrainedBox(
                              // At least 44pt with the padding of the tab.
                              constraints: const BoxConstraints(
                                minWidth: 12,
                                maxWidth: 160,
                              ),
                              child: McTabBar._buildTab(context, label),
                            ),
                          ),
                        ),
                    ],
                  ),
                  ?widget.trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves only through [select]. TabBar calls [animateTo] for a tap, before the
/// parent has had a chance to accept or reject the selection.
class _SelectionController extends TabController {
  _SelectionController({
    required super.length,
    required super.initialIndex,
    required super.vsync,
  });

  void select(int index, {required bool animate}) => super.animateTo(
    index,
    duration: animate ? kTabScrollDuration : Duration.zero,
  );

  @override
  void animateTo(int value, {Duration? duration, Curve curve = Curves.ease}) {}
}

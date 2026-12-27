import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import 'mc_page_bottom_space.dart';

/// Centers a loading or empty state in the space that the slivers before it
/// leave free above the bottom bars.
///
/// Must be the last sliver of a page. `McPageScaffold` appends space for the
/// safe area and its bottom bars after it, so [SliverFillRemaining] would
/// center too low and make the page scroll. A [child] taller than the free
/// space scrolls with the page.
///
/// ```dart
/// McPageScaffold(
///   title: '消息',
///   slivers: const [McSliverCenter(child: McLoading(title: '加载中'))],
/// );
/// ```
class McSliverCenter extends StatelessWidget {
  const McSliverCenter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = McPageBottomSpace.of(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(
              0,
              constraints.viewportMainAxisExtent -
                  constraints.precedingScrollExtent -
                  bottom,
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

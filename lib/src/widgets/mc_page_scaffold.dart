import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_motion.dart';
import '../responsive/mc_responsive.dart';
import '../theme/mc_context.dart';
import '../theme/mc_spacing.dart';

/// Navigation bar style for [McPageScaffold].
enum McNavigationBarStyle { large, compact }

/// Configuration for an optional HIG-compliant embedded search bar inside
/// [McPageScaffold] (36pt height, 300 ms cancel-button reveal).
class McPageSearchConfig {
  const McPageSearchConfig({
    this.controller,
    this.focusNode,
    this.placeholder = 'Search',
    this.cancelText = 'Cancel',
    this.onChanged,
    this.onSubmitted,
    this.onCancel,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String placeholder;
  final String cancelText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onCancel;
}

/// Full-page scaffold with an optional Cupertino navigation bar,
/// scroll-aware translucent chrome, optional pull-to-refresh and embedded
/// search bar, responsive content centering, and an optional bottom bar.
class McPageScaffold extends StatelessWidget {
  const McPageScaffold({
    super.key,
    this.title,
    this.leading,
    this.trailing,
    this.previousPageTitle,
    this.navigationBarStyle = McNavigationBarStyle.large,
    this.alwaysShowMiddle = true,
    this.transitionBetweenRoutes = true,
    this.automaticBackgroundVisibility = true,
    this.onRefresh,
    this.searchConfig,
    this.bottomBar,
    this.backgroundColor,
    this.maxContentWidth,
    this.padding,
    this.scrollController,
    this.physics = const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    this.resizeToAvoidBottomInset = true,
    this.child,
    this.slivers,
  }) : assert(
         child != null || slivers != null,
         'McPageScaffold requires either child or slivers.',
       ),
       assert(
         child == null || slivers == null,
         'McPageScaffold cannot receive both child and slivers.',
       );

  final String? title;
  final Widget? leading;
  final Widget? trailing;
  final String? previousPageTitle;
  final McNavigationBarStyle navigationBarStyle;
  final bool alwaysShowMiddle;
  final bool transitionBetweenRoutes;

  /// When `true` (default), the navigation bar stays transparent without a
  /// hard divider at scroll offset 0 and fades in its translucent blur &
  /// hairline border once content scrolls underneath (10pt threshold).
  final bool automaticBackgroundVisibility;

  /// Optional pull-to-refresh callback. Injects a native
  /// [CupertinoSliverRefreshControl] (100pt trigger, 60pt resting extent).
  final Future<void> Function()? onRefresh;

  /// Optional embedded HIG search bar placed right below the navigation bar.
  final McPageSearchConfig? searchConfig;

  final Widget? bottomBar;

  /// Page background. Defaults to [McColors.groupedBackground].
  final Color? backgroundColor;

  final double? maxContentWidth;
  final EdgeInsets? padding;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;
  final bool resizeToAvoidBottomInset;
  final Widget? child;
  final List<Widget>? slivers;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final contentPadding =
        padding ?? McResponsive.pagePadding(context, narrow: 16, wide: 24);
    final contentMaxWidth =
        maxContentWidth ?? McResponsive.contentMaxWidth(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafeArea = MediaQuery.paddingOf(context).bottom;
    final bg = backgroundColor ?? m.groupedBackground;

    return CupertinoPageScaffold(
      backgroundColor: bg,
      resizeToAvoidBottomInset: bottomBar == null
          ? resizeToAvoidBottomInset
          : false,
      child: Stack(
        children: [
          CustomScrollView(
            controller: scrollController,
            physics: physics,
            slivers: [
              if (title != null)
                switch (navigationBarStyle) {
                  McNavigationBarStyle.large => CupertinoSliverNavigationBar(
                    largeTitle: Text(
                      title!,
                      style: TextStyle(
                        color: m.foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    leading: leading,
                    trailing: trailing,
                    previousPageTitle: previousPageTitle,
                    alwaysShowMiddle: alwaysShowMiddle,
                    transitionBetweenRoutes: transitionBetweenRoutes,
                    automaticBackgroundVisibility:
                        automaticBackgroundVisibility,
                    backgroundColor: bg.withValues(alpha: 0.9),
                    border: Border(
                      bottom: BorderSide(
                        color: m.border.withValues(alpha: 0.35),
                        width: 0.35,
                      ),
                    ),
                    automaticallyImplyLeading: leading == null,
                    padding: const EdgeInsetsDirectional.only(
                      start: McSpacing.md,
                      end: McSpacing.md,
                    ),
                  ),
                  McNavigationBarStyle.compact => _McCompactNavigationBarSliver(
                    title: title!,
                    leading: leading,
                    trailing: trailing,
                    previousPageTitle: previousPageTitle,
                    transitionBetweenRoutes: transitionBetweenRoutes,
                    automaticBackgroundVisibility:
                        automaticBackgroundVisibility,
                    backgroundColor: bg,
                  ),
                },
              if (onRefresh != null)
                CupertinoSliverRefreshControl(onRefresh: onRefresh),
              if (searchConfig != null)
                SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentMaxWidth),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          contentPadding.left,
                          McSpacing.xs,
                          contentPadding.right,
                          McSpacing.xs,
                        ),
                        child: _McEmbeddedSearchBar(config: searchConfig!),
                      ),
                    ),
                  ),
                ),
              if (slivers != null)
                ...slivers!
              else
                // Measure the actual laid-out height. Intrinsic sizing via
                // SliverFillRemaining cannot handle LayoutBuilder descendants.
                SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentMaxWidth),
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: contentPadding.left,
                          right: contentPadding.right,
                          top: contentPadding.top,
                          bottom: bottomBar == null
                              ? contentPadding.bottom + bottomSafeArea
                              : 120 + bottomInset + bottomSafeArea,
                        ),
                        child: child!,
                      ),
                    ),
                  ),
                ),
              if (slivers != null)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: bottomBar == null
                        ? bottomSafeArea
                        : 120 + bottomInset + bottomSafeArea,
                  ),
                ),
            ],
          ),
          if (bottomBar != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: contentMaxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        contentPadding.left,
                        0,
                        contentPadding.right,
                        12 + bottomInset,
                      ),
                      child: bottomBar!,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _McEmbeddedSearchBar extends StatefulWidget {
  const _McEmbeddedSearchBar({required this.config});

  final McPageSearchConfig config;

  @override
  State<_McEmbeddedSearchBar> createState() => _McEmbeddedSearchBarState();
}

class _McEmbeddedSearchBarState extends State<_McEmbeddedSearchBar> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsController = false;
  bool _ownsFocusNode = false;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _initNodes();
  }

  void _initNodes() {
    if (widget.config.controller != null) {
      _controller = widget.config.controller!;
      _ownsController = false;
    } else {
      _controller = TextEditingController();
      _ownsController = true;
    }
    if (widget.config.focusNode != null) {
      _focusNode = widget.config.focusNode!;
      _ownsFocusNode = false;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
    _focusNode.addListener(_onFocusChange);
    _active = _focusNode.hasFocus;
  }

  void _onFocusChange() {
    if (_active == _focusNode.hasFocus) return;
    setState(() => _active = _focusNode.hasFocus);
  }

  @override
  void didUpdateWidget(covariant _McEmbeddedSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.controller != widget.config.controller) {
      if (_ownsController) _controller.dispose();
      if (widget.config.controller != null) {
        _controller = widget.config.controller!;
        _ownsController = false;
      } else {
        _controller = TextEditingController();
        _ownsController = true;
      }
    }
    if (oldWidget.config.focusNode != widget.config.focusNode) {
      _focusNode.removeListener(_onFocusChange);
      if (_ownsFocusNode) _focusNode.dispose();
      if (widget.config.focusNode != null) {
        _focusNode = widget.config.focusNode!;
        _ownsFocusNode = false;
      } else {
        _focusNode = FocusNode();
        _ownsFocusNode = true;
      }
      _focusNode.addListener(_onFocusChange);
      _active = _focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (_ownsController) _controller.dispose();
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  void _handleCancel() {
    _controller.clear();
    _focusNode.unfocus();
    widget.config.onChanged?.call('');
    widget.config.onCancel?.call();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final reduced = McMotion.reduceMotionOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 300);

    return SizedBox(
      height: McSpacing.searchFieldHeight,
      child: Row(
        children: [
          Expanded(
            child: CupertinoSearchTextField(
              controller: _controller,
              focusNode: _focusNode,
              placeholder: widget.config.placeholder,
              style: TextStyle(color: m.foreground, fontSize: 16),
              placeholderStyle: TextStyle(
                color: m.secondaryLabel,
                fontSize: 16,
              ),
              onChanged: widget.config.onChanged,
              onSubmitted: widget.config.onSubmitted,
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: Curves.easeInOut,
            alignment: AlignmentDirectional.centerStart,
            child: _active
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, McSpacing.searchFieldHeight),
                      onPressed: _handleCancel,
                      child: Text(
                        widget.config.cancelText,
                        style: TextStyle(color: m.primary, fontSize: 16),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _McCompactNavigationBarSliver extends StatelessWidget {
  const _McCompactNavigationBarSliver({
    required this.title,
    this.leading,
    this.trailing,
    this.previousPageTitle,
    required this.transitionBetweenRoutes,
    required this.automaticBackgroundVisibility,
    required this.backgroundColor,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final String? previousPageTitle;
  final bool transitionBetweenRoutes;
  final bool automaticBackgroundVisibility;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final navigationBar = CupertinoNavigationBar(
      middle: Text(
        title,
        style: TextStyle(color: m.foreground, fontWeight: FontWeight.w700),
      ),
      leading: leading,
      trailing: trailing,
      previousPageTitle: previousPageTitle,
      automaticallyImplyLeading: leading == null,
      transitionBetweenRoutes: transitionBetweenRoutes,
      automaticBackgroundVisibility: automaticBackgroundVisibility,
      backgroundColor: backgroundColor.withValues(alpha: 0.9),
      border: Border(
        bottom: BorderSide(
          color: m.border.withValues(alpha: 0.35),
          width: 0.35,
        ),
      ),
      padding: const EdgeInsetsDirectional.only(
        start: McSpacing.md,
        end: McSpacing.md,
      ),
    );

    return SliverPersistentHeader(
      pinned: true,
      delegate: _McCompactNavigationBarDelegate(
        navigationBar: navigationBar,
        height:
            navigationBar.preferredSize.height +
            MediaQuery.paddingOf(context).top,
      ),
    );
  }
}

class _McCompactNavigationBarDelegate extends SliverPersistentHeaderDelegate {
  const _McCompactNavigationBarDelegate({
    required this.navigationBar,
    required this.height,
  });

  final CupertinoNavigationBar navigationBar;
  final double height;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return navigationBar;
  }

  @override
  bool shouldRebuild(_McCompactNavigationBarDelegate oldDelegate) {
    return navigationBar != oldDelegate.navigationBar ||
        height != oldDelegate.height;
  }
}

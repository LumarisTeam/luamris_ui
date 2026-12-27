import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/mc_motion.dart';
import '../responsive/mc_responsive.dart';
import '../theme/mc_context.dart';
import '../theme/mc_spacing.dart';
import '../theme/mc_text_styles.dart';
import 'mc_app_bar.dart';
import 'mc_page_bottom_space.dart';
import 'mc_search_field.dart';

/// Navigation bar style for [McPageScaffold].
enum McNavigationBarStyle {
  /// A large title that scrolls away with the content and then appears in the
  /// bar.
  large,

  /// A title that always stays in the bar.
  compact,
}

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

/// Page whose content scrolls under a [McAppBar] and down to the bottom edge of
/// the screen, keeping the safe area clear at both ends of the scroll.
///
/// The default constructor scrolls a [child] or [slivers], optionally with a
/// large title, pull-to-refresh and a search bar. [McPageScaffold.builder] is
/// for pages that bring their own scroll views, such as tabs.
///
/// Works in both `CupertinoApp` and `MaterialApp`.
class McPageScaffold extends StatefulWidget {
  const McPageScaffold({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.onBackPressed,
    this.trailing,
    this.actions,
    this.bottom,
    this.navigationBarStyle = McNavigationBarStyle.large,
    this.onRefresh,
    this.searchConfig,
    this.bottomBar,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.maxContentWidth,
    this.padding,
    this.scrollController,
    this.physics = const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
    this.resizeToAvoidBottomInset = true,
    this.child,
    this.slivers,
    @Deprecated('Has no effect. The back button is a plain chevron.')
    this.previousPageTitle,
    @Deprecated('Has no effect. The large title is shown only once.')
    this.alwaysShowMiddle = true,
    @Deprecated('Has no effect. The bar moves with its page.')
    this.transitionBetweenRoutes = true,
    @Deprecated('Has no effect. The bar follows McGlassTheme.')
    this.automaticBackgroundVisibility = true,
  }) : bodyBuilder = null,
       assert(
         child != null || slivers != null,
         'McPageScaffold requires either child or slivers.',
       ),
       assert(
         child == null || slivers == null,
         'McPageScaffold cannot receive both child and slivers.',
       ),
       assert(
         trailing == null || actions == null,
         'McPageScaffold cannot receive both trailing and actions.',
       );

  /// Passes the height of the bar plus the safe area to [bodyBuilder], which
  /// adds it to the padding of its scroll view. The title stays in the bar.
  const McPageScaffold.builder({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.onBackPressed,
    this.actions,
    this.bottom,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    required Widget Function(BuildContext context, EdgeInsets safePadding)
    this.bodyBuilder,
  }) : navigationBarStyle = McNavigationBarStyle.compact,
       trailing = null,
       onRefresh = null,
       searchConfig = null,
       bottomBar = null,
       maxContentWidth = null,
       padding = null,
       scrollController = null,
       physics = null,
       keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
       child = null,
       slivers = null,
       previousPageTitle = null,
       alwaysShowMiddle = true,
       transitionBetweenRoutes = true,
       automaticBackgroundVisibility = true;

  final String? title;

  /// Replaces [title] in the bar, for example with a search field.
  final Widget? titleWidget;

  /// Replaces the back button.
  final Widget? leading;
  final VoidCallback? onBackPressed;

  /// A single action. Use [actions] for several.
  final Widget? trailing;
  final List<Widget>? actions;

  /// Below the bar, usually a `McTabBar`.
  final PreferredSizeWidget? bottom;
  final McNavigationBarStyle navigationBarStyle;

  /// Optional pull-to-refresh callback.
  final Future<void> Function()? onRefresh;

  /// Optional search bar that scrolls with the content.
  final McPageSearchConfig? searchConfig;

  /// Floats above the end of the content, such as a page's main button.
  final Widget? bottomBar;

  /// Tab bar of the page, usually a `McBottomBar`.
  final Widget? bottomNavigationBar;

  /// Page background. Defaults to [McColors.groupedBackground].
  final Color? backgroundColor;

  final double? maxContentWidth;
  final EdgeInsets? padding;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;
  final bool resizeToAvoidBottomInset;
  final Widget? child;
  final List<Widget>? slivers;
  final Widget Function(BuildContext context, EdgeInsets safePadding)?
  bodyBuilder;

  @Deprecated('Has no effect. The back button is a plain chevron.')
  final String? previousPageTitle;
  @Deprecated('Has no effect. The large title is shown only once.')
  final bool alwaysShowMiddle;
  @Deprecated('Has no effect. The bar moves with its page.')
  final bool transitionBetweenRoutes;
  @Deprecated('Has no effect. The bar follows McGlassTheme.')
  final bool automaticBackgroundVisibility;

  @override
  State<McPageScaffold> createState() => _McPageScaffoldState();
}

class _McPageScaffoldState extends State<McPageScaffold> {
  final GlobalKey _largeTitleKey = GlobalKey();

  /// Whether the large title has scrolled under the bar.
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);

  bool get _hasLargeTitle =>
      widget.navigationBarStyle == McNavigationBarStyle.large &&
      widget.title != null &&
      widget.titleWidget == null;

  bool get _hasBar =>
      widget.title != null ||
      widget.titleWidget != null ||
      widget.leading != null ||
      widget.onBackPressed != null ||
      widget.trailing != null ||
      widget.actions != null ||
      widget.bottom != null;

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final pixels = notification.metrics.pixels;
    // A refresh header that collapses starts a scroll during layout, when sizes
    // may not be read.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateCollapsed(pixels);
      });
    } else {
      _updateCollapsed(pixels);
    }
    return false;
  }

  void _updateCollapsed(double pixels) {
    final title = _largeTitleKey.currentContext?.findRenderObject();
    // A sliver far off screen may have been dropped with its render object.
    if (title is RenderBox && title.hasSize) {
      _collapsed.value = pixels > title.size.height - 12;
    }
  }

  @override
  Widget build(BuildContext context) {
    final trailing = widget.trailing;
    // Material resets the text style. Keep the one of a CupertinoApp, but not
    // the red warning style that a MaterialApp has outside of a Material.
    final ambient = DefaultTextStyle.of(context).style;
    final keepsAmbient = ambient.decorationStyle != TextDecorationStyle.double;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: widget.bottomNavigationBar != null,
      backgroundColor: widget.backgroundColor ?? context.mc.groupedBackground,
      resizeToAvoidBottomInset:
          widget.bottomBar == null && widget.resizeToAvoidBottomInset,
      appBar: _hasBar
          ? McAppBar(
              title: widget.title,
              titleWidget: _hasLargeTitle
                  ? _buildInlineTitle()
                  : widget.titleWidget,
              leading: widget.leading,
              onBackPressed: widget.onBackPressed,
              actions: trailing == null ? widget.actions : [trailing],
              bottom: widget.bottom,
              hideFrostedAtRest: _hasLargeTitle,
            )
          : null,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: Builder(
        builder: (context) {
          final body = _buildBody(context);
          return keepsAmbient
              ? DefaultTextStyle(style: ambient, child: body)
              : body;
        },
      ),
    );
  }

  Widget _buildInlineTitle() => ValueListenableBuilder(
    valueListenable: _collapsed,
    builder: (context, collapsed, child) => ExcludeSemantics(
      excluding: !collapsed,
      child: AnimatedOpacity(
        opacity: collapsed ? 1 : 0,
        duration: McMotion.reduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        child: child,
      ),
    ),
    child: Text(widget.title!, style: McAppBar.titleStyle),
  );

  Widget _buildBody(BuildContext context) {
    // Includes the bars, because the body extends behind them.
    final safe = MediaQuery.paddingOf(context);
    if (widget.bodyBuilder case final builder?) return builder(context, safe);

    final padding =
        widget.padding ??
        McResponsive.pagePadding(context, narrow: 16, wide: 24);
    final sides = EdgeInsets.only(
      left: safe.left + padding.left,
      right: safe.right + padding.right,
    );
    final maxWidth =
        widget.maxContentWidth ?? McResponsive.contentMaxWidth(context);
    final bottomBar = widget.bottomBar;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSpace = safe.bottom + (bottomBar == null ? 0 : 120 + keyboard);
    final search = widget.searchConfig;

    Widget centered(Widget child) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );

    final scrollView = McPageBottomSpace(
      height: bottomSpace,
      child: CustomScrollView(
        controller: widget.scrollController,
        physics: widget.physics,
        keyboardDismissBehavior: widget.keyboardDismissBehavior,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(top: safe.top),
            sliver: widget.onRefresh == null
                ? null
                : CupertinoSliverRefreshControl(onRefresh: widget.onRefresh),
          ),
          if (_hasLargeTitle)
            SliverToBoxAdapter(
              child: centered(
                Padding(
                  key: _largeTitleKey,
                  padding: sides.copyWith(top: 4, bottom: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Semantics(
                      header: true,
                      child: Text(
                        widget.title!,
                        style: McTextStyles.largeTitle(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (search != null)
            SliverToBoxAdapter(
              child: centered(
                Padding(
                  padding: sides.copyWith(
                    top: McSpacing.xs,
                    bottom: McSpacing.xs,
                  ),
                  child: _McEmbeddedSearchBar(config: search),
                ),
              ),
            ),
          ...?widget.slivers,
          // Measure the actual laid-out height. Intrinsic sizing via
          // SliverFillRemaining cannot handle LayoutBuilder descendants.
          // The boundary keeps scrolling from repainting the page; it does not
          // clip shadows.
          if (widget.child case final child?)
            SliverToBoxAdapter(
              child: centered(
                Padding(
                  padding: sides.copyWith(
                    top: padding.top,
                    bottom: bottomBar == null ? padding.bottom : 0,
                  ),
                  child: RepaintBoundary(child: child),
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: bottomSpace)),
        ],
      ),
    );

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: bottomBar == null
          ? scrollView
          : Stack(
              fit: StackFit.expand,
              children: [
                scrollView,
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Padding(
                      padding: sides.copyWith(
                        bottom: safe.bottom + 12 + keyboard,
                      ),
                      child: bottomBar,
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

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: McSpacing.searchFieldHeight),
      child: Row(
        children: [
          Expanded(
            child: McSearchField(
              controller: _controller,
              focusNode: _focusNode,
              placeholder: widget.config.placeholder,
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

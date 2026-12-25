import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

import '../theme/mc_glass.dart';
import '../theme/mc_scroll_edge.dart';
import 'mc_frosted_bar.dart';
import 'mc_glass_action_group.dart';
import 'mc_page_header.dart';
import 'mc_platform_view_scope.dart';

/// App bar for Material pages.
///
/// With Liquid Glass there is no bar background: the back button and actions
/// float in glass capsules, and content dissolves as it scrolls under them.
/// Otherwise it is a frosted bar. `McPageScaffold` lets content scroll under
/// it.
class McAppBar extends StatelessWidget implements PreferredSizeWidget {
  const McAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.bottom,
    this.leading,
    this.showBackButton,
    this.onBackPressed,
    this.translucent = true,
    this.hideFrostedAtRest = false,
    this.showBottomBorder = false,
    this.isMainPage = false,
    this.centerTitle,
    this.backgroundColor,
    this.elevation = 0,
  });

  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  /// Replaces the back button.
  final Widget? leading;

  /// Defaults to showing it when the route can pop or [onBackPressed] is set.
  final bool? showBackButton;
  final VoidCallback? onBackPressed;

  /// Whether to draw the frosted bar or scroll edge. Ignored when
  /// [backgroundColor] is set.
  final bool translucent;

  /// When true and Liquid Glass is off, omits the frosted backdrop until
  /// content scrolls underneath (used for large-title pages).
  final bool hideFrostedAtRest;
  final bool showBottomBorder;

  /// Main tab pages have no back button and a leading title that lines up with
  /// [McPageHeader].
  final bool isMainPage;

  /// Defaults to true, except for [isMainPage].
  final bool? centerTitle;
  final Color? backgroundColor;
  final double elevation;

  static const double _edge = 16;

  /// Room for a custom [leading], such as a "Close" text button.
  static const double _leadingWidth = 112;

  static const TextStyle titleStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
  );

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final bar = McGlassTheme(
      style: McPlatformViewScope.barStyleOf(context),
      child: Builder(builder: _buildBar),
    );
    // A CupertinoApp has no Material strings, which AppBar insists on.
    return Localizations.of<MaterialLocalizations>(
              context,
              MaterialLocalizations,
            ) !=
            null
        ? bar
        : Localizations.override(
            context: context,
            delegates: const [DefaultMaterialLocalizations.delegate],
            child: bar,
          );
  }

  Widget _buildBar(BuildContext context) {
    // Only this route counts: a dialog above a root page must not give it a
    // back button.
    final canPop =
        ModalRoute.of(context)?.canPop ?? Navigator.of(context).canPop();
    final isLiquid = McGlassTheme.isLiquid(context);
    final actions = this.actions;

    return AppBar(
      // Pressed glass buttons swell past the toolbar.
      clipBehavior: isLiquid ? Clip.none : null,
      title:
          titleWidget ??
          Text(
            title ?? '',
            style: isMainPage ? McPageHeader.titleStyle : titleStyle,
          ),
      actions: actions == null || actions.isEmpty
          ? null
          : isLiquid
          ? [
              Center(child: McGlassActionGroup(children: actions)),
              const SizedBox(width: _edge),
            ]
          : actions,
      bottom: bottom,
      automaticallyImplyLeading: false,
      leading: leading != null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(start: _edge),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: leading,
              ),
            )
          : showBackButton ?? (canPop || onBackPressed != null)
          ? _buildBackButton(context, isLiquid: isLiquid)
          : null,
      leadingWidth: leading != null
          ? _leadingWidth
          : isLiquid
          ? _edge + McGlassActionGroup.height
          : null,
      backgroundColor: backgroundColor ?? Colors.transparent,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: elevation,
      centerTitle: centerTitle ?? !isMainPage,
      titleSpacing: isMainPage ? _edge : null,
      flexibleSpace: !translucent || backgroundColor != null
          ? null
          // A fade would mix page text with the tabs in [bottom].
          : bottom == null
          ? McScrollEdge(
              hideFallbackAtRest: hideFrostedAtRest,
              fallback: McFrostedBar(showBottomBorder: showBottomBorder),
            )
          : McFrostedBar(showBottomBorder: showBottomBorder),
    );
  }

  Widget _buildBackButton(BuildContext context, {required bool isLiquid}) {
    final Widget button = IconButton(
      icon: const Icon(CupertinoIcons.chevron_back),
      onPressed: onBackPressed ?? () => Navigator.of(context).maybePop(),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    );
    if (!isLiquid) return button;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: _edge),
      child: Center(child: McGlassActionGroup(children: [button])),
    );
  }
}

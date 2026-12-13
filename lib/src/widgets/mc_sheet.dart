import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/physics.dart';

import '../motion/mc_motion.dart';
import '../responsive/mc_responsive.dart';
import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';

/// Shows an Apple HIG card-style modal sheet.
///
/// - On phones (`width < 768`), presents a native [CupertinoSheetRoute]: the
///   sheet slides up to an 8% top gap with 12pt rounded top corners, the
///   underlying route scales back to `0.9165×` with 12pt corners, nested
///   sheets stack progressively, and the sheet can be interactively dragged
///   down to dismiss.
/// - On tablets / desktop (`width >= 768`), presents a centered glass modal
///   window bounded to [McResponsive.sheetMaxWidth] (560pt) driven by
///   [McMotion.appleStandard] spring physics.
///
/// Use [showMcSheet] for full sub-flows, forms, and detail views; use
/// `showMcBottomSheet` for lightweight floating cards or multi-detent drawers.
Future<T?> showMcSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool enableDrag = true,
  bool useRootNavigator = false,
  bool barrierDismissible = true,
  double? maxWidth,
  double? maxHeight,
}) {
  if (McResponsive.isPhone(context)) {
    return Navigator.of(
      context,
      rootNavigator: useRootNavigator,
    ).push<T>(McSheetRoute<T>(builder: builder, enableDrag: enableDrag));
  }

  final effectiveMaxWidth = maxWidth ?? McResponsive.sheetMaxWidth(context);
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _McDesktopSheetRoute<T>(
      builder: builder,
      barrierDismissible: barrierDismissible,
      maxWidth: effectiveMaxWidth,
      maxHeight: maxHeight,
    ),
  );
}

/// Cupertino stacked card-sheet route with automatic reduce-motion fallback.
class McSheetRoute<T> extends CupertinoSheetRoute<T> {
  McSheetRoute({
    required WidgetBuilder builder,
    super.settings,
    super.enableDrag = true,
  }) : super(
         scrollableBuilder: (context, controller) => enableDrag
             ? PrimaryScrollController(
                 controller: controller,
                 child: Builder(builder: builder),
               )
             : builder(context),
       );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (McMotion.reduceMotionOf(context)) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
          reverseCurve: Curves.easeIn,
        ),
        child: child,
      );
    }
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

class _McDesktopSheetRoute<T> extends PopupRoute<T> {
  _McDesktopSheetRoute({
    required this.builder,
    required this.barrierDismissible,
    required this.maxWidth,
    this.maxHeight,
  });

  final WidgetBuilder builder;
  final double maxWidth;
  final double? maxHeight;

  @override
  final bool barrierDismissible;

  @override
  Color get barrierColor => const Color(0x66000000);

  @override
  String get barrierLabel => 'Dismiss';

  @override
  Duration get transitionDuration => McMotion.appleModalDuration;

  @override
  AnimationController createAnimationController() {
    return AnimationController.unbounded(vsync: navigator!);
  }

  @override
  Simulation? createSimulation({required bool forward}) {
    final target = forward ? 1.0 : 0.0;
    final start = controller!.value;
    if (navigator != null && McMotion.reduceMotionOf(navigator!.context)) {
      return null;
    }
    return SpringSimulation(
      McMotion.appleStandard,
      start,
      target,
      0.0,
      tolerance: McMotion.appleStandardTolerance,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final m = context.mc;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final resolvedMaxHeight = maxHeight ?? viewportHeight * 0.84;
    final borderRadius = BorderRadius.circular(McRadii.panel);

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: resolvedMaxHeight,
            ),
            child: McSmoothCorners.clip(
              borderRadius: borderRadius,
              side: BorderSide(
                color: m.border.withValues(alpha: 0.35),
                width: 0.5,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: m.surfaceRaised.withValues(alpha: 0.96),
                    boxShadow: m.cardShadow,
                  ),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: m.foreground,
                      fontSize: 16,
                      decoration: TextDecoration.none,
                    ),
                    child: Builder(builder: builder),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final t = animation.value.clamp(0.0, 1.0);
    if (McMotion.reduceMotionOf(context)) {
      return Opacity(opacity: t, child: child);
    }
    final scale = lerpDouble(0.96, 1.0, animation.value)!;
    return Opacity(
      opacity: t,
      child: Transform.scale(scale: scale, child: child),
    );
  }
}

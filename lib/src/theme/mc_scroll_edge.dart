import 'package:flutter/scheduler.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show ProgressiveBlur;
import 'package:material_ui/material_ui.dart';

import 'mc_glass.dart';

/// Blur and fade that content dissolves into as it scrolls under a header,
/// drawn in one shader pass. Without Liquid Glass it shows [fallback].
///
/// Invisible until something has scrolled underneath, so a page at rest is
/// never blurred. It stays strong over the header itself and fades out just
/// below it, so scrolled text does not collide with the title.
///
/// Follows the scroll notifications of the enclosing [Scaffold]. Without one it
/// cannot tell whether the page is at rest and is always shown, so that text
/// under the clock stays legible.
///
/// Follows one page at a time. When several lists are kept alive, as in an
/// [IndexedStack], give each its own edge inside its own [Scaffold] or
/// [ScrollNotificationObserver].
class McScrollEdge extends StatefulWidget {
  const McScrollEdge({
    super.key,
    this.color,
    this.maxSigma = 16,
    this.fallback = const SizedBox.expand(),
    this.hideFallbackAtRest = false,
    this.fallbackBuilder,
  });

  /// Page color the content fades into. Defaults to the scaffold background.
  final Color? color;
  final double maxSigma;

  /// Shown without Liquid Glass. Pass it here instead of swapping widgets, so
  /// the scroll state is still known when the style changes.
  final Widget fallback;

  /// When true, [fallback] stays absent until content scrolls under the edge,
  /// avoiding backdrop blur bleeding upward from large titles at rest.
  final bool hideFallbackAtRest;

  /// Replaces [fallback] with one that fades itself, given a progress above 0
  /// and up to 1; it is absent at rest. Needed for several [BackdropFilter]s:
  /// fading them together with an [Opacity] stops the blur.
  final Widget Function(BuildContext context, double progress)? fallbackBuilder;

  @override
  State<McScrollEdge> createState() => _McScrollEdgeState();
}

class _McScrollEdgeState extends State<McScrollEdge> {
  /// How far the fade reaches below the header.
  static const double _overhang = 18;

  ScrollNotificationObserverState? _observer;
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final observer = ScrollNotificationObserver.maybeOf(context);
    if (observer == _observer) return;
    _observer?.removeListener(_onScroll);
    _observer = observer?..addListener(_onScroll);
    // A list that was scrolled before this mounted sends no notification.
    if (observer != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _findScrolled());
    }
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return;
    // A list that shrinks while scrolled reports its new offset during layout,
    // when neither sizes nor setState may be used.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _update(notification.metrics, notification.context);
      });
    } else {
      _update(notification.metrics, notification.context);
    }
  }

  void _findScrolled() {
    final observer = _observer;
    if (!mounted || observer == null || !observer.mounted) return;
    void visit(Element element) {
      if (_visible) return;
      if (element case StatefulElement(state: final ScrollableState list)
          when list.position.axis == Axis.vertical) {
        // Covered routes and hidden tabs stay in the tree.
        if (list.position.hasContentDimensions &&
            TickerMode.getValuesNotifier(element).value.enabled) {
          _update(list.position, list.notificationContext);
        }
        return;
      }
      element.visitChildElements(visit);
    }

    observer.context.visitChildElements(visit);
  }

  void _update(ScrollMetrics metrics, BuildContext? source) {
    if (!mounted) return;
    // A reversed list, such as a chat, ends at the header.
    final hidden = metrics.axisDirection == AxisDirection.up
        ? metrics.extentAfter
        : metrics.extentBefore;
    final visible = hidden > 1;
    if (visible == _visible) return;

    // Lists that start below the header never scroll under it.
    if (source == null || !source.mounted) return;
    final list = source.findRenderObject();
    final own = context.findRenderObject();
    if (list is! RenderBox || own is! RenderBox) return;
    if (!list.attached || !list.hasSize || !own.attached || !own.hasSize) {
      return;
    }
    final listTop = list.localToGlobal(Offset.zero).dy;
    final edgeBottom = own.localToGlobal(Offset(0, own.size.height)).dy;
    if (listTop >= edgeBottom - 1) return;

    setState(() => _visible = visible);
  }

  @override
  Widget build(BuildContext context) {
    final end = _visible || _observer == null ? 1.0 : 0.0;
    if (!McGlassTheme.isLiquid(context)) {
      final fallbackBuilder = widget.fallbackBuilder;
      if (fallbackBuilder == null && !widget.hideFallbackAtRest) {
        return widget.fallback;
      }
      return IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: end),
          duration: const Duration(milliseconds: 180),
          builder: (context, t, _) => t == 0
              ? const SizedBox.expand()
              : fallbackBuilder?.call(context, t) ??
                    Opacity(opacity: t, child: widget.fallback),
        ),
      );
    }
    final tint = widget.color ?? Theme.of(context).scaffoldBackgroundColor;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: end),
        duration: const Duration(milliseconds: 180),
        builder: (context, t, _) => t == 0
            ? const SizedBox.expand()
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: -_overhang,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ProgressiveBlur(
                          maxSigma: widget.maxSigma * t,
                          falloff: 0.7,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0, 0.72, 1],
                              colors: [
                                tint.withValues(alpha: 0.94 * t),
                                tint.withValues(alpha: 0.82 * t),
                                tint.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

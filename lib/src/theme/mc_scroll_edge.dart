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
/// Must be inside a [Scaffold], whose scroll notifications it follows.
class McScrollEdge extends StatefulWidget {
  const McScrollEdge({
    super.key,
    this.color,
    this.maxSigma = 16,
    this.fallback = const SizedBox.expand(),
    this.hideFallbackAtRest = false,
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
        _update(notification);
      });
    } else {
      _update(notification);
    }
  }

  void _update(ScrollNotification notification) {
    if (!mounted) return;
    final metrics = notification.metrics;
    // Lists that start below the header never scroll under it.
    final source = notification.context;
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

    final visible = metrics.extentBefore > 1;
    if (visible != _visible) setState(() => _visible = visible);
  }

  @override
  Widget build(BuildContext context) {
    if (!McGlassTheme.isLiquid(context)) {
      if (!widget.hideFallbackAtRest) return widget.fallback;
      return IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _visible ? 1 : 0),
          duration: const Duration(milliseconds: 180),
          builder: (context, t, _) => t == 0
              ? const SizedBox.expand()
              : Opacity(opacity: t, child: widget.fallback),
        ),
      );
    }
    final tint = widget.color ?? Theme.of(context).scaffoldBackgroundColor;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _visible ? 1 : 0),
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

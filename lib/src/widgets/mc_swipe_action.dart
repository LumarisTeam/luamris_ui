import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';

import '../motion/mc_haptics.dart';
import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';

/// An explicit action revealed by [McSwipeAction].
@immutable
class McSwipeActionItem {
  const McSwipeActionItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.showLabel = true,
    this.isDestructive = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  /// Hide the visible label when an icon is present, keeping it for semantics.
  final bool showLabel;
  final bool isDestructive;
  final Color? backgroundColor;
  final Color? foregroundColor;
}

/// Wraps a row or card with horizontal swipe actions.
///
/// [leftActions] appear on the physical left when swiping right;
/// [rightActions] appear on the physical right when swiping left, including in
/// RTL layouts.
///
/// A swipe only reveals the buttons. Set [allowLeftFullSwipe] or
/// [allowRightFullSwipe] to also run an action by swiping all the way, similar
/// to SwiftUI's `swipeActions(allowsFullSwipe:)`: dragging past
/// [fullSwipeThreshold] of the row width arms the outermost action
/// (`leftActions.first` on the left, `rightActions.last` on the right), expands
/// it across the revealed area with haptic feedback, and executes it on
/// release. The caller owns business state and deletion confirmation. Use a
/// stable key when placing this widget in a changing list.
class McSwipeAction extends StatefulWidget {
  const McSwipeAction({
    super.key,
    required this.child,
    this.leftActions = const [],
    this.rightActions = const [],
    this.enabled = true,
    this.actionWidth = 80,
    this.allowLeftFullSwipe = false,
    this.allowRightFullSwipe = false,
    this.fullSwipeThreshold = 0.6,
    this.borderRadius = McRadii.cardBorder,
    this.backgroundColor,
  }) : assert(actionWidth >= 44 && actionWidth < double.infinity),
       assert(fullSwipeThreshold > 0 && fullSwipeThreshold <= 1);

  final Widget child;
  final List<McSwipeActionItem> leftActions;
  final List<McSwipeActionItem> rightActions;
  final bool enabled;

  /// Preferred width per action. Panes are capped at 80% of the row width.
  /// Keep the number of actions small so labels fit on narrow screens.
  final double actionWidth;

  /// Whether swiping right past [fullSwipeThreshold] directly triggers
  /// `leftActions.first` on release. Defaults to `false`: the pane only opens.
  final bool allowLeftFullSwipe;

  /// Whether swiping left past [fullSwipeThreshold] directly triggers
  /// `rightActions.last` on release. Defaults to `false`: the pane only opens.
  final bool allowRightFullSwipe;

  /// Fraction of the row width that must be dragged to arm a full-swipe
  /// trigger. Always requires dragging past the revealed action pane. Unused on
  /// a side that does not allow full swipe.
  final double fullSwipeThreshold;

  final BorderRadiusGeometry borderRadius;

  /// Opaque surface behind the child, defaulting to the theme's card color.
  final Color? backgroundColor;

  @override
  State<McSwipeAction> createState() => _McSwipeActionState();
}

class _McSwipeActionState extends State<McSwipeAction>
    with TickerProviderStateMixin {
  static const double _disarmHysteresis = 12;

  /// Signed horizontal displacement in logical pixels:
  /// `> 0` reveals [McSwipeAction.leftActions],
  /// `< 0` reveals [McSwipeAction.rightActions].
  late final _position = AnimationController.unbounded(vsync: this);

  /// `0` = equal-width buttons, `1` = primary action expanded for full swipe.
  late final _expand = AnimationController.unbounded(vsync: this);

  /// `0` = not armed, `1` = left full-swipe armed, `-1` = right full-swipe armed.
  int _armedSide = 0;

  @override
  void initState() {
    super.initState();
    _position.addStatusListener(_onPositionStatus);
  }

  void _onPositionStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        _position.value.abs() < 0.5 &&
        _armedSide == 0 &&
        _expand.value != 0) {
      _expand.value = 0;
    }
  }

  @override
  void didUpdateWidget(McSwipeAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled ||
        (_position.value > 0 && widget.leftActions.isEmpty) ||
        (_position.value < 0 && widget.rightActions.isEmpty)) {
      _position.value = 0;
      _armedSide = 0;
      _expand.value = 0;
    } else if ((_armedSide == 1 && !widget.allowLeftFullSwipe) ||
        (_armedSide == -1 && !widget.allowRightFullSwipe)) {
      _armedSide = 0;
      _expand.value = 0;
    }
  }

  void _settle(double target, {double? velocity}) {
    McMotion.springTo(
      _position,
      target,
      spring: McMotion.springA,
      velocity: velocity,
      reduceMotion: McMotion.reduceMotionOf(context),
    );
  }

  void _animateExpand(double target) {
    McMotion.springTo(
      _expand,
      target,
      spring: McMotion.springB,
      reduceMotion: McMotion.reduceMotionOf(context),
    );
  }

  void _close() {
    // Every row hears every outside tap, so a closed one must stay idle.
    if (_position.value.abs() < 0.5 && !_position.isAnimating) return;
    _armedSide = 0;
    _settle(0);
    if (_position.value.abs() < 0.5) {
      _expand.value = 0;
    }
  }

  void _invoke(McSwipeActionItem action) {
    _close();
    action.onPressed();
  }

  double _triggerDistance(double rowWidth, double paneExtent) => math.max(
    rowWidth * widget.fullSwipeThreshold,
    math.min(paneExtent + 32.0, rowWidth * 0.9),
  );

  void _updateArmedState(
    double offset, {
    required double rowWidth,
    required double leftExtent,
    required double rightExtent,
  }) {
    final canLeft = widget.allowLeftFullSwipe && widget.leftActions.isNotEmpty;
    final canRight =
        widget.allowRightFullSwipe && widget.rightActions.isNotEmpty;

    int nextArmed = _armedSide;
    if (offset > 0 && canLeft) {
      final threshold = _triggerDistance(rowWidth, leftExtent);
      if (_armedSide == -1) {
        nextArmed = 0;
      }
      if (nextArmed == 0 && offset >= threshold) {
        nextArmed = 1;
      } else if (nextArmed == 1 && offset < threshold - _disarmHysteresis) {
        nextArmed = 0;
      }
    } else if (offset < 0 && canRight) {
      final threshold = _triggerDistance(rowWidth, rightExtent);
      if (_armedSide == 1) {
        nextArmed = 0;
      }
      if (nextArmed == 0 && offset.abs() >= threshold) {
        nextArmed = -1;
      } else if (nextArmed == -1 &&
          offset.abs() < threshold - _disarmHysteresis) {
        nextArmed = 0;
      }
    } else {
      nextArmed = 0;
    }

    if (nextArmed != _armedSide) {
      final wasArmed = _armedSide != 0;
      _armedSide = nextArmed;
      if (_armedSide != 0) {
        McHaptics.medium();
        _animateExpand(1);
      } else if (wasArmed) {
        McHaptics.light();
        _animateExpand(0);
      }
    }
  }

  @override
  void dispose() {
    _position.removeStatusListener(_onPositionStatus);
    _position.dispose();
    _expand.dispose();
    super.dispose();
  }

  Widget _actionButton(
    McSwipeActionItem action, {
    required double width,
    required double expand,
    required bool isPrimary,
    required bool isLeft,
  }) {
    final m = context.mc;
    final bgColor =
        action.backgroundColor ??
        (action.isDestructive ? m.destructive : m.primary);
    final fgColor = action.foregroundColor ?? m.onAccent;

    if (!isPrimary && width < 1) {
      return SizedBox(width: width);
    }

    final content = IconTheme(
      data: IconThemeData(color: fgColor, size: 22),
      child: DefaultTextStyle(
        style: TextStyle(
          color: fgColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
        child: !action.showLabel && action.icon != null
            ? Icon(action.icon, semanticLabel: action.label)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (action.icon != null) ...[
                    Icon(action.icon),
                    const SizedBox(height: 4),
                  ],
                  Flexible(
                    child: Text(
                      action.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );

    Widget buttonChild;
    if (isPrimary) {
      final alignment = Alignment.lerp(
        Alignment.center,
        isLeft ? Alignment.centerRight : Alignment.centerLeft,
        expand,
      )!;
      buttonChild = Align(
        alignment: alignment,
        child: SizedBox(
          width: math.min(width, widget.actionWidth),
          child: Center(child: content),
        ),
      );
    } else {
      final opacity = (1.0 - expand * 1.5).clamp(0.0, 1.0);
      buttonChild = ClipRect(
        child: OverflowBox(
          minWidth: 0,
          maxWidth: widget.actionWidth,
          child: Opacity(opacity: opacity, child: content),
        ),
      );
    }

    return SizedBox(
      width: width,
      child: ColoredBox(
        color: bgColor,
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          borderRadius: BorderRadius.zero,
          onPressed: () => _invoke(action),
          child: buttonChild,
        ),
      ),
    );
  }

  Widget _pane(
    List<McSwipeActionItem> actions, {
    required double totalWidth,
    required double expand,
    required bool isLeft,
  }) {
    final n = actions.length;
    final t = expand.clamp(0.0, 1.0);
    final primaryIndex = isLeft ? 0 : n - 1;
    final siblingWidth = n > 1 ? (totalWidth / n) * (1.0 - t) : 0.0;
    final primaryWidth = totalWidth - siblingWidth * (n - 1);

    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < n; i++)
          _actionButton(
            actions[i],
            width: i == primaryIndex ? primaryWidth : siblingWidth,
            expand: t,
            isPrimary: i == primaryIndex,
            isLeft: isLeft,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled ||
        (widget.leftActions.isEmpty && widget.rightActions.isEmpty)) {
      return widget.child;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        assert(
          constraints.hasBoundedWidth,
          'McSwipeAction requires a bounded width.',
        );
        final rowWidth = constraints.maxWidth;
        final left = math.min(
          widget.leftActions.length * widget.actionWidth,
          rowWidth * 0.8,
        );
        final right = math.min(
          widget.rightActions.length * widget.actionWidth,
          rowWidth * 0.8,
        );
        final maxLeft = widget.leftActions.isEmpty
            ? 0.0
            : (widget.allowLeftFullSwipe ? rowWidth : left);
        final maxRight = widget.rightActions.isEmpty
            ? 0.0
            : (widget.allowRightFullSwipe ? rowWidth : right);

        return TapRegion(
          onTapOutside: (_) => _close(),
          child: Semantics(
            container: true,
            customSemanticsActions: {
              for (final action in [
                ...widget.leftActions,
                ...widget.rightActions,
              ])
                CustomSemanticsAction(label: action.label): () =>
                    _invoke(action),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (_) {
                _position.stop();
                if (_position.value.abs() < 0.5) {
                  _armedSide = 0;
                  _expand.value = 0;
                }
              },
              onHorizontalDragUpdate: (details) {
                final next = (_position.value + details.delta.dx).clamp(
                  -maxRight,
                  maxLeft,
                );
                _position.value = next;
                _updateArmedState(
                  next,
                  rowWidth: rowWidth,
                  leftExtent: left,
                  rightExtent: right,
                );
              },
              onHorizontalDragEnd: (details) {
                final velocity = details.velocity.pixelsPerSecond.dx;
                final offset = _position.value;
                final armed = _armedSide;

                if (armed == 1 &&
                    velocity >= -500 &&
                    widget.leftActions.isNotEmpty) {
                  _armedSide = 0;
                  _settle(0);
                  widget.leftActions.first.onPressed();
                  return;
                }
                if (armed == -1 &&
                    velocity <= 500 &&
                    widget.rightActions.isNotEmpty) {
                  _armedSide = 0;
                  _settle(0);
                  widget.rightActions.last.onPressed();
                  return;
                }

                if (_armedSide != 0) {
                  _armedSide = 0;
                  _animateExpand(0);
                }

                final double target;
                if (velocity.abs() > 500) {
                  target = velocity > 0
                      ? (left > 0 ? left : 0.0)
                      : (right > 0 ? -right : 0.0);
                } else if (offset > 0) {
                  target = offset >= left * 0.5 ? left : 0.0;
                } else if (offset < 0) {
                  target = offset.abs() >= right * 0.5 ? -right : 0.0;
                } else {
                  target = 0.0;
                }
                _settle(target, velocity: velocity.clamp(-2000.0, 2000.0));
              },
              onHorizontalDragCancel: () {
                _armedSide = 0;
                _animateExpand(0);
                _close();
              },
              child: McSmoothCorners.clip(
                borderRadius: McSmoothCorners.resolve(
                  context,
                  widget.borderRadius,
                ),
                child: AnimatedBuilder(
                  animation: Listenable.merge([_position, _expand]),
                  child: ColoredBox(
                    color: widget.backgroundColor ?? context.mc.card,
                    child: widget.child,
                  ),
                  builder: (context, child) {
                    final raw = _position.value.clamp(-maxRight, maxLeft);
                    final offset = raw.abs() < 0.5 ? 0.0 : raw;
                    final isLeft = offset > 0;
                    final extent = isLeft ? left : right;
                    final absOffset = offset.abs();
                    final paneWidth = math.max(absOffset, extent);
                    final expand = _expand.value.clamp(0.0, 1.0);

                    return Stack(
                      children: [
                        if (offset != 0)
                          Positioned(
                            left: isLeft ? 0 : null,
                            right: !isLeft ? 0 : null,
                            top: 0,
                            bottom: 0,
                            width: absOffset,
                            child: ClipRect(
                              child: OverflowBox(
                                alignment: isLeft
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                minWidth: paneWidth,
                                maxWidth: paneWidth,
                                child: _pane(
                                  isLeft
                                      ? widget.leftActions
                                      : widget.rightActions,
                                  totalWidth: paneWidth,
                                  expand: expand,
                                  isLeft: isLeft,
                                ),
                              ),
                            ),
                          ),
                        Transform.translate(
                          offset: Offset(offset, 0),
                          child: Stack(
                            children: [
                              IgnorePointer(
                                ignoring: offset != 0,
                                child: child,
                              ),
                              if (offset != 0)
                                Positioned.fill(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    excludeFromSemantics: true,
                                    onTap: _close,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

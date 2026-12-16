import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';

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
    this.isDestructive = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool isDestructive;
  final Color? backgroundColor;
  final Color? foregroundColor;
}

/// Wraps a row or card with horizontal swipe actions.
///
/// [leftActions] appear on the physical left when swiping right;
/// [rightActions] appear on the physical right when swiping left, including in
/// RTL layouts. A swipe only reveals buttons; it never executes an action or
/// removes the child. The caller owns business state and deletion confirmation.
/// Use a stable key when placing this widget in a changing list.
class McSwipeAction extends StatefulWidget {
  const McSwipeAction({
    super.key,
    required this.child,
    this.leftActions = const [],
    this.rightActions = const [],
    this.enabled = true,
    this.actionWidth = 80,
    this.borderRadius = McRadii.cardBorder,
    this.backgroundColor,
  }) : assert(actionWidth >= 44 && actionWidth < double.infinity);

  final Widget child;
  final List<McSwipeActionItem> leftActions;
  final List<McSwipeActionItem> rightActions;
  final bool enabled;

  /// Preferred width per action. Panes are capped at 80% of the row width.
  /// Keep the number of actions small so labels fit on narrow screens.
  final double actionWidth;
  final BorderRadiusGeometry borderRadius;

  /// Opaque surface behind the child, defaulting to the theme's card color.
  final Color? backgroundColor;

  @override
  State<McSwipeAction> createState() => _McSwipeActionState();
}

class _McSwipeActionState extends State<McSwipeAction>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController.unbounded(vsync: this);

  @override
  void didUpdateWidget(McSwipeAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled ||
        (_position.value > 0 && widget.leftActions.isEmpty) ||
        (_position.value < 0 && widget.rightActions.isEmpty)) {
      _position.value = 0;
    }
  }

  void _settle(double target) {
    McMotion.springTo(
      _position,
      target,
      spring: McMotion.springA,
      reduceMotion: McMotion.reduceMotionOf(context),
    );
  }

  void _close() => _settle(0);

  void _invoke(McSwipeActionItem action) {
    _close();
    action.onPressed();
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  Widget _pane(List<McSwipeActionItem> actions) {
    final m = context.mc;
    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final action in actions)
          Expanded(
            child: ColoredBox(
              color:
                  action.backgroundColor ??
                  (action.isDestructive ? m.destructive : m.primary),
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                borderRadius: BorderRadius.zero,
                onPressed: () => _invoke(action),
                child: IconTheme(
                  data: IconThemeData(
                    color: action.foregroundColor ?? m.onAccent,
                    size: 22,
                  ),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: action.foregroundColor ?? m.onAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    child: Column(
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
                ),
              ),
            ),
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
        final left = math.min(
          widget.leftActions.length * widget.actionWidth,
          constraints.maxWidth * 0.8,
        );
        final right = math.min(
          widget.rightActions.length * widget.actionWidth,
          constraints.maxWidth * 0.8,
        );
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
              onHorizontalDragStart: (_) => _position.stop(),
              onHorizontalDragUpdate: (details) {
                final offset = _position.value >= 0
                    ? _position.value * left
                    : _position.value * right;
                final next = (offset + details.delta.dx).clamp(-right, left);
                _position.value = next == 0
                    ? 0
                    : next / (next > 0 ? left : right);
              },
              onHorizontalDragEnd: (details) {
                final velocity = details.velocity.pixelsPerSecond.dx;
                final value = _position.value;
                final target = velocity.abs() > 500
                    ? (velocity > 0
                          ? (left > 0 ? 1.0 : 0.0)
                          : (right > 0 ? -1.0 : 0.0))
                    : (value.abs() >= 0.5 ? value.sign : 0.0);
                _settle(target);
              },
              onHorizontalDragCancel: _close,
              child: McSmoothCorners.clip(
                borderRadius: McSmoothCorners.resolve(
                  context,
                  widget.borderRadius,
                ),
                child: AnimatedBuilder(
                  animation: _position,
                  child: ColoredBox(
                    color: widget.backgroundColor ?? context.mc.card,
                    child: widget.child,
                  ),
                  builder: (context, child) {
                    final raw = _position.value.clamp(-1.0, 1.0);
                    final value = raw.abs() < 0.001 ? 0.0 : raw;
                    final extent = value >= 0 ? left : right;
                    final offset = value * extent;
                    return Stack(
                      children: [
                        if (offset != 0)
                          Positioned(
                            left: offset > 0 ? 0 : null,
                            right: offset < 0 ? 0 : null,
                            top: 0,
                            bottom: 0,
                            width: offset.abs(),
                            child: ClipRect(
                              child: OverflowBox(
                                alignment: offset > 0
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                minWidth: extent,
                                maxWidth: extent,
                                child: _pane(
                                  offset > 0
                                      ? widget.leftActions
                                      : widget.rightActions,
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

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassSpring, OffsetSpringBuilder, SpringBuilder;
// Not exported by the package; see mc_jelly.dart.
// ignore: implementation_imports
import 'package:liquid_glass_widgets/src/renderer/liquid_glass_renderer.dart'
    show RawLiquidStretch;
import 'package:material_ui/material_ui.dart';

import '../motion/mc_haptics.dart';
import '../motion/mc_jelly.dart';
import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import 'mc_menu_highlight.dart';

/// Horizontal alignment of an [McPopoverMenu] relative to its trigger.
///
/// The menu still flips to the other side when the requested alignment would
/// run off screen, so this is a preference rather than a hard constraint.
enum McPopoverMenuAlignment {
  /// Align the menu's leading edge with the trigger's leading edge.
  start,

  /// Center the menu on the trigger.
  center,

  /// Align the menu's trailing edge with the trigger's trailing edge.
  end,
}

/// A single entry in an [McPopoverMenu].
@immutable
class McPopoverMenuItem<T> {
  const McPopoverMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.isDestructive = false,
    this.isDefault = false,
    this.enabled = true,
  });

  final T value;
  final String label;

  /// Optional leading icon.
  final IconData? icon;

  /// Overrides the icon color. Defaults to the label color.
  final Color? iconColor;

  /// Paints the label (and default icon color) with the danger color.
  final bool isDestructive;

  /// Emphasizes the label.
  final bool isDefault;

  /// Disabled entries are dimmed and do not fire `onSelected`.
  final bool enabled;
}

/// An iOS-style popover dropdown anchored to [child].
///
/// Tapping [child] inserts the menu into the root [Overlay] and keeps it
/// attached to the trigger with a [CompositedTransformTarget] /
/// [CompositedTransformFollower] pair, so the menu follows the trigger when
/// the trigger moves (keyboard insets, rotation, animations, …).
///
/// The menu:
/// * flips above the trigger when there is not enough room below;
/// * flips / shifts horizontally to stay inside the safe area;
/// * becomes scrollable when the available vertical space is too short;
/// * previews rows while dragging and selects on release (drag outside to cancel);
///   with Liquid Glass the highlight glides between rows and the panel leans
///   toward the finger;
/// * supports keyboard navigation and closes on Escape, outside tap or selection.
///
/// ```dart
/// McPopoverMenu<int>(
///   items: const [
///     McPopoverMenuItem(value: 0, label: '第一学期'),
///     McPopoverMenuItem(value: 1, label: '第二学期'),
///   ],
///   selectedValue: _term,
///   matchTriggerWidth: true,
///   onSelected: (value) => setState(() => _term = value),
///   child: const Text('选择学期'),
/// );
/// ```
class McPopoverMenu<T> extends StatefulWidget {
  const McPopoverMenu({
    super.key,
    required this.items,
    required this.onSelected,
    required this.child,
    this.selectedValue,
    this.width = 224,
    this.matchTriggerWidth = false,
    this.radius = McRadii.card,
    this.backgroundColor,
    this.borderColor,
    this.barrierColor,
    this.shadows,
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    this.itemHeight = 44,
    this.offset = const Offset(0, 8),
    this.alignment = McPopoverMenuAlignment.start,
    this.showCheckmark = true,
    this.animationDuration = const Duration(milliseconds: 170),
    this.animationCurve = Curves.easeOutCubic,
    this.enabled = true,
    this.openOnTap = true,
    this.openOnLongPress = false,
    this.liftChild = false,
    this.enableHapticFeedback = true,
    this.onOpenChanged,
  });

  /// Menu entries, rendered in order.
  final List<McPopoverMenuItem<T>> items;

  /// Called with the tapped or drag-selected entry's value, then the menu closes.
  final ValueChanged<T> onSelected;

  /// The widget that opens the menu. It should not handle taps itself.
  final Widget child;

  /// Value used to render the selected row and its checkmark.
  ///
  /// When null, no row is marked as selected.
  final T? selectedValue;

  /// Menu width. Ignored when [matchTriggerWidth] is true.
  final double width;

  /// Sizes the menu to the trigger's width — ideal for dropdown-style fields.
  final bool matchTriggerWidth;

  /// Corner radius of the menu surface.
  final double radius;

  /// Menu background. Defaults to a semi-transparent card color.
  final Color? backgroundColor;

  /// Hairline border color. Defaults to a translucent separator.
  final Color? borderColor;

  /// Color painted behind the menu while it is open. Transparent by default.
  final Color? barrierColor;

  /// Custom elevation shadows. Defaults to a soft ambient shadow.
  final List<BoxShadow>? shadows;

  /// Padding around the entries inside the menu surface.
  final EdgeInsetsGeometry padding;

  /// Minimum height of an entry.
  final double itemHeight;

  /// Gap between the trigger and the menu. [Offset.dx] nudges the menu
  /// horizontally before it is clamped to the screen.
  final Offset offset;

  /// Preferred horizontal alignment.
  final McPopoverMenuAlignment alignment;

  /// Whether the selected row shows a checkmark.
  final bool showCheckmark;

  /// Open / close animation duration.
  final Duration animationDuration;

  /// Open / close animation curve.
  final Curve animationCurve;

  /// When false, tapping [child] does nothing.
  final bool enabled;

  /// Whether a tap on [child] opens the menu.
  ///
  /// Set this to false together with [openOnLongPress] when the trigger has
  /// its own tap behaviour (e.g. a schedule header that jumps on tap and opens
  /// the menu on long press).
  final bool openOnTap;

  /// Whether a long press on [child] opens the menu. Keep holding and slide
  /// onto an enabled row, then release to select it.
  final bool openOnLongPress;

  /// Raises a copy of [child] above the dimmed, blurred page while the menu is
  /// open, as context menus do. [child] is built twice, so it must not contain
  /// a [GlobalKey].
  final bool liftChild;

  final bool enableHapticFeedback;

  /// Notifies the trigger when the menu starts opening or closing, e.g. to
  /// rotate a chevron.
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<McPopoverMenu<T>> createState() => _McPopoverMenuState<T>();
}

class _McPopoverMenuState<T> extends State<McPopoverMenu<T>>
    with TickerProviderStateMixin {
  static const double _screenMargin = 8;

  /// iOS 18.5 menu open/close springs (337ms bounce:0.2 / 409ms critically damped).
  static final SpringDescription _openSpring = McMotion.applePopoverOpen;
  static final SpringDescription _closeSpring = McMotion.applePopoverClose;
  static const Curve _exitCurve = McMotion.curveX;
  static const Curve _rowCurve = McMotion.curveE;
  static const int _rowStaggerMs = 22;
  static const int _rowDurationMs = 120;
  static const int _rowStaggerMaxRows = 8;
  static const Duration _exitDuration = Duration(milliseconds: 110);
  static const double _closedSpring = 0.5; // scale 0.97 on exit.
  static const double _enterScale = 0.94;
  static const double _enterShift = 4;

  // Liquid Glass: the panel grows out of its trigger and collapses back into
  // it, so it starts much smaller and needs longer to leave.
  static const double _liquidEnterScale = 0.3;
  static const Duration _liquidEnterDuration = Duration(milliseconds: 200);
  static const Duration _liquidExitDuration = Duration(milliseconds: 220);
  static const double _liquidExtraRadius = 6;
  static const double _maxDragStretch = 24;

  /// How far the panel leans toward a finger at its edge, and how much it
  /// swells while touched.
  static const double _dragLean = 9;
  static const double _pressGrowth = 8;

  /// Growth of the lifted child, in logical pixels of its longest side.
  static const double _liftGrowth = 12;

  final LayerLink _layerLink = LayerLink();
  final GlobalKey _triggerKey = GlobalKey();
  final GlobalKey _panelKey = GlobalKey();
  final GlobalKey _rowsKey = GlobalKey();
  late final FocusNode _triggerFocus = FocusNode(
    debugLabel: 'Popover trigger',
    onKeyEvent: _onTriggerKey,
  );
  final FocusNode _menuFocus = FocusNode(debugLabel: 'Popover menu');
  final List<GlobalKey> _rowKeys = [];
  late final AnimationController _controller;
  late final AnimationController _geometryController;
  late final AnimationController _rowsController;

  OverlayEntry? _entry;
  _McPopoverGeometry? _geometry;

  /// The route of this menu, followed by those around it.
  final List<ModalRoute<dynamic>> _routes = [];
  int? _activeIndex;

  /// The row under the finger, in the coordinates of the row column.
  Rect? _highlight;
  bool _showTriggerFocus = false;
  bool _closing = false;
  bool _instant = false;
  bool _liquid = false;
  Widget Function(Widget)? _withGlassStyle;
  CapturedThemes? _childThemes;

  /// How far the finger pulls the panel along.
  Offset _dragStretch = Offset.zero;

  /// Bumped when only [_dragStretch] changed, so that following the finger does
  /// not rebuild the rows.
  final ValueNotifier<int> _stretchRevision = ValueNotifier(0);
  int? _selectionPointer;
  Offset? _pointerStart;
  bool _dragging = false;
  bool _scrolling = false;

  bool get _touched => _dragging || _selectionPointer != null;

  void _tick(Future<void> Function() haptic) {
    if (widget.enableHapticFeedback) haptic();
  }

  void _resetDrag() {
    _selectionPointer = null;
    _pointerStart = null;
    _dragging = false;
    _scrolling = false;
    _dragStretch = Offset.zero;
    _highlight = null;
  }

  void _updateDrag(Offset position) {
    if (_entry == null || _closing || !widget.enabled) return;
    final panel = _panelKey.currentContext?.findRenderObject() as RenderBox?;
    _updateDragStretch(panel, position);
    int? active;
    Rect? highlight;
    final rows = _rowsKey.currentContext?.findRenderObject();
    if (panel != null &&
        panel.attached &&
        (Offset.zero & panel.size).contains(panel.globalToLocal(position))) {
      for (var index = 0; index < widget.items.length; index++) {
        if (!_isEnabledAt(index) || index >= _rowKeys.length) continue;
        final row =
            _rowKeys[index].currentContext?.findRenderObject() as RenderBox?;
        if (row != null &&
            row.attached &&
            (Offset.zero & row.size).contains(row.globalToLocal(position))) {
          active = index;
          if (_liquid) {
            highlight =
                row.localToGlobal(Offset.zero, ancestor: rows) & row.size;
          }
          break;
        }
      }
    }
    if (_activeIndex == active) return;
    _activeIndex = active;
    _highlight = highlight;
    // The first touch is silent, as a plain tap has its own haptic.
    if (active != null && _dragging) _tick(McHaptics.selection);
    _entry?.markNeedsBuild();
  }

  void _updateDragStretch(RenderBox? panel, Offset position) {
    if (!_liquid || _instant || panel == null || !panel.attached) return;
    if (!_dragging) return;
    final local = panel.globalToLocal(position);
    final nearest = Offset(
      local.dx.clamp(0, panel.size.width),
      local.dy.clamp(0, panel.size.height),
    );
    final outside = local - nearest;
    final center = panel.size.center(Offset.zero);
    // Mostly vertical: rows are chosen by sliding up and down.
    final lean = Offset(
      (nearest.dx - center.dx) / center.dx * _dragLean * 0.3,
      (nearest.dy - center.dy) / center.dy * _dragLean,
    );
    final stretch = outside == Offset.zero
        ? lean
        : lean +
              outside /
                  outside.distance *
                  McMotion.rubberBand(outside.distance, _maxDragStretch);
    if (stretch == _dragStretch) return;
    _dragStretch = stretch;
    _stretchRevision.value++;
  }

  void _endDrag() {
    final index = _dragging && !_scrolling ? _activeIndex : null;
    final wasTouched = _dragging || (_liquid && _touched);
    _resetDrag();
    if (!wasTouched) return;
    _activeIndex = null;
    _entry?.markNeedsBuild();
    if (index != null && _isEnabledAt(index)) _select(widget.items[index]);
  }

  void _cancelDrag() {
    _resetDrag();
    _activeIndex = null;
    _entry?.markNeedsBuild();
  }

  void _onSelectionMove(PointerMoveEvent event) {
    if (_selectionPointer != event.pointer || _scrolling) return;
    if (!_dragging &&
        (event.position - _pointerStart!).distance <= kTouchSlop) {
      return;
    }
    _dragging = true;
    _updateDrag(event.position);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && _closing) _finishClose();
      });
    // Unbounded so the spring may overshoot and keep its velocity when the
    // target changes mid-flight (open → close → open).
    _geometryController = AnimationController.unbounded(vsync: this, value: 0);
    _rowsController = AnimationController(vsync: this);
  }

  void _springTo(double target, {required bool opening}) {
    if (_instant) {
      _geometryController.value = target;
      return;
    }
    _geometryController.animateWith(
      SpringSimulation(
        _liquid
            ? (opening ? McJelly.open : McJelly.close)
            : (opening ? _openSpring : _closeSpring),
        _geometryController.value,
        target,
        _geometryController.velocity,
      ),
    );
  }

  Duration get _rowsDuration {
    final rows = math.min(widget.items.length, _rowStaggerMaxRows);
    return Duration(
      milliseconds: _rowDurationMs + _rowStaggerMs * math.max(0, rows - 1),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _liquid = McGlassTheme.isLiquid(context);
    if (McMotion.reduceMotionOf(context) && _entry != null) {
      _refreshOverlay();
    }
  }

  @override
  void didUpdateWidget(covariant McPopoverMenu<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_entry != null) _refreshOverlay();
  }

  void _refreshOverlay() {
    final entry = _entry;
    // The root overlay may be outside the subtree Flutter is rebuilding.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || entry == null || !identical(entry, _entry)) return;
      if (!widget.enabled || widget.items.isEmpty) {
        _close(immediate: true);
        return;
      }
      if (_activeIndex case final index? when !_isEnabledAt(index)) {
        _activeIndex = null;
        _highlight = null;
      }
      if (McMotion.reduceMotionOf(context)) {
        _instant = true;
        if (_closing) {
          _finishClose();
          return;
        }
        _controller.value = 1;
        _geometryController.value = 1;
        _rowsController.value = 1;
      }
      entry.markNeedsBuild();
    });
  }

  @override
  void dispose() {
    _detachRoute();
    _entry?.remove();
    _entry = null;
    _controller.dispose();
    _geometryController.dispose();
    _rowsController.dispose();
    _stretchRevision.dispose();
    _triggerFocus.dispose();
    _menuFocus.dispose();
    super.dispose();
  }

  /// Closes the menu when a page covers its own route or, with nested
  /// navigators, one around it, so the overlay never lingers over that page.
  void _attachRoute() {
    _detachRoute();
    BuildContext? inner = context;
    while (inner != null) {
      final route = ModalRoute.of(inner);
      if (route == null) break;
      route.secondaryAnimation?.addListener(_onRouteChanged);
      _routes.add(route);
      inner = route.navigator?.context;
    }
  }

  void _detachRoute() {
    for (final route in _routes) {
      route.secondaryAnimation?.removeListener(_onRouteChanged);
    }
    _routes.clear();
  }

  void _onRouteChanged() {
    if (!mounted) return;
    final covered = _routes.any(
      (route) => (route.secondaryAnimation?.value ?? 0) > 0 || !route.isCurrent,
    );
    if (covered) _close(immediate: true, restoreFocus: false);
  }

  void _toggle() {
    if (_entry != null && !_closing) {
      _close();
    } else {
      _open();
    }
  }

  void _open({bool keyboard = false, bool fromEnd = false}) {
    if (!mounted || !widget.enabled || widget.items.isEmpty) return;
    if (_entry != null && !_closing) return;

    final geometry = _resolveGeometry();
    if (geometry == null) return;

    _geometry = geometry;
    _withGlassStyle = McGlassTheme.capture(context);
    if (widget.liftChild) {
      _childThemes = InheritedTheme.capture(from: context, to: null);
    }
    _closing = false;
    _instant =
        keyboard ||
        McMotion.reduceMotionOf(context) ||
        widget.animationDuration == Duration.zero;
    _activeIndex = keyboard ? _initialIndex(fromEnd: fromEnd) : null;

    if (_entry case final entry?) {
      entry.markNeedsBuild();
    } else {
      final entry = OverlayEntry(
        builder: (_) => _withGlassStyle!(Builder(builder: _buildOverlay)),
      );
      _entry = entry;
      Overlay.of(context, rootOverlay: true).insert(entry);
      _attachRoute();
      _updateTrigger();
    }
    final freshOpen = _controller.value == 0 && _geometryController.value == 0;
    _controller.duration = _liquid
        ? _liquidEnterDuration
        : widget.animationDuration;
    _controller.reverseDuration = _liquid
        ? _liquidExitDuration
        : widget.animationDuration < _exitDuration
        ? widget.animationDuration
        : _exitDuration;
    _rowsController.duration = _rowsDuration;
    if (_instant) {
      _controller.value = 1;
      _geometryController.value = 1;
      _rowsController.value = 1;
    } else {
      // Interrupted close: continue from the current value and velocity.
      _controller.forward();
      _springTo(1, opening: true);
      if (freshOpen) _rowsController.forward(from: 0);
    }
    if (!keyboard) {
      _tick(widget.liftChild ? McHaptics.heavy : McHaptics.selection);
    }
    _menuFocus.requestFocus();
    if (_activeIndex case final index?) _revealRow(index);
    widget.onOpenChanged?.call(true);
  }

  void _close({bool immediate = false, bool restoreFocus = true}) {
    final entry = _entry;
    if (entry == null) return;
    if (_closing) {
      if (immediate) _finishClose();
      return;
    }

    _closing = true;
    if (restoreFocus &&
        _routes.every((route) => route.isCurrent) &&
        _triggerFocus.canRequestFocus) {
      _triggerFocus.requestFocus();
    }
    if (immediate || _instant || _controller.value == 0) {
      _finishClose();
    } else {
      entry.markNeedsBuild();
      _controller.reverse();
      _springTo(_liquid ? 0 : _closedSpring, opening: false);
    }
    widget.onOpenChanged?.call(false);
  }

  void _finishClose() {
    _resetDrag();
    _detachRoute();
    _entry?.remove();
    _entry = null;
    _closing = false;
    _updateTrigger();
    _geometryController.stop();
    _rowsController.stop();
    _controller.value = 0;
    _geometryController.value = 0;
    _rowsController.value = 0;
  }

  /// Hides or shows the original of a lifted child.
  void _updateTrigger() {
    if (!widget.liftChild || !mounted) return;
    // A route change can close the menu while widgets are being built.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _updateTrigger());
    } else {
      setState(() {});
    }
  }

  void _select(McPopoverMenuItem<T> item, {bool keyboard = false}) {
    if (_closing || !widget.enabled || !item.enabled) return;
    if (!keyboard) {
      if (item.isDestructive) {
        _tick(McHaptics.medium);
      } else {
        _tick(McHaptics.selection);
      }
    }
    try {
      widget.onSelected(item.value);
    } finally {
      _close(immediate: keyboard);
    }
  }

  bool _isEnabledAt(int index) =>
      index >= 0 && index < widget.items.length && widget.items[index].enabled;

  int? _initialIndex({required bool fromEnd}) {
    final selected = widget.selectedValue == null
        ? -1
        : widget.items.indexWhere(
            (item) => item.enabled && item.value == widget.selectedValue,
          );
    if (selected != -1) return selected;
    final index = fromEnd
        ? widget.items.lastIndexWhere((item) => item.enabled)
        : widget.items.indexWhere((item) => item.enabled);
    return index == -1 ? null : index;
  }

  void _moveSelection(int direction) {
    final count = widget.items.length;
    var index = _activeIndex ?? (direction > 0 ? -1 : 0);
    for (var checked = 0; checked < count; checked++) {
      index = (index + direction) % count;
      if (!_isEnabledAt(index)) continue;
      _activeIndex = index;
      _entry?.markNeedsBuild();
      _revealRow(index);
      return;
    }
  }

  void _revealRow(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _closing || _entry == null || _activeIndex != index) {
        return;
      }
      if (index < _rowKeys.length && _rowKeys[index].currentContext != null) {
        Scrollable.ensureVisible(_rowKeys[index].currentContext!);
      }
    });
  }

  KeyEventResult _onMenuKey(FocusNode node, KeyEvent event) {
    if (_closing) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (event is KeyDownEvent || event is KeyRepeatEvent) {
        _moveSelection(key == LogicalKeyboardKey.arrowDown ? 1 : -1);
      }
      return KeyEventResult.handled;
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.escape) {
      _close(immediate: true);
    } else if (key == LogicalKeyboardKey.tab) {
      _close(immediate: true);
      if (HardwareKeyboard.instance.isShiftPressed) {
        _triggerFocus.previousFocus();
      } else {
        _triggerFocus.nextFocus();
      }
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space) {
      final index = _activeIndex ?? _initialIndex(fromEnd: false);
      if (index != null && _isEnabledAt(index)) {
        _select(widget.items[index], keyboard: true);
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _onBarrierTap(TapUpDetails details) {
    if (!_closing) {
      _close();
      return;
    }
    final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (widget.openOnTap &&
        box != null &&
        box.attached &&
        (Offset.zero & box.size).contains(
          box.globalToLocal(details.globalPosition),
        )) {
      _open();
    }
  }

  KeyEventResult _onTriggerKey(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    if (_entry != null && !_closing) return _onMenuKey(node, event);
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.space &&
        key != LogicalKeyboardKey.arrowDown &&
        key != LogicalKeyboardKey.arrowUp) {
      return KeyEventResult.ignored;
    }
    _open(keyboard: true, fromEnd: key == LogicalKeyboardKey.arrowUp);
    return KeyEventResult.handled;
  }

  /// Measures the trigger in overlay coordinates and decides which side of it
  /// the menu can occupy.
  _McPopoverGeometry? _resolveGeometry() {
    final triggerContext = _triggerKey.currentContext;
    final triggerBox = triggerContext?.findRenderObject() as RenderBox?;
    final overlay = Overlay.of(context, rootOverlay: true);
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (triggerBox == null ||
        overlayBox == null ||
        !triggerBox.attached ||
        !overlayBox.attached) {
      return null;
    }

    final triggerRect = MatrixUtils.transformRect(
      triggerBox.getTransformTo(overlayBox),
      Offset.zero & triggerBox.size,
    );
    final screenSize = overlayBox.size;

    // The trigger's sheet may have already consumed the system padding.
    // Measure in the same coordinate space as the root overlay.
    final media = MediaQuery.maybeOf(overlay.context);
    final safePadding = media?.padding ?? EdgeInsets.zero;
    final viewInsets = media?.viewInsets ?? EdgeInsets.zero;
    final safe = Rect.fromLTRB(
      _screenMargin + safePadding.left,
      _screenMargin + safePadding.top,
      math.max(
        _screenMargin + safePadding.left,
        screenSize.width - _screenMargin - safePadding.right,
      ),
      math.max(
        _screenMargin + safePadding.top,
        screenSize.height -
            _screenMargin -
            safePadding.bottom -
            viewInsets.bottom,
      ),
    );

    final requestedWidth = widget.matchTriggerWidth
        ? triggerRect.width
        : widget.width;
    final safeWidth = safe.width > 0 ? safe.width : screenSize.width;
    final width = requestedWidth.clamp(0.0, safeWidth);

    final estimatedHeight =
        widget.items.length * widget.itemHeight + widget.padding.vertical;
    final gap = math.max(0.0, widget.offset.dy);
    final spaceBelow = safe.bottom - triggerRect.bottom - gap;
    final spaceAbove = triggerRect.top - safe.top - gap;

    // Prefer below when it fits; otherwise take whichever side has more room.
    final placeBelow =
        spaceBelow >= estimatedHeight || spaceBelow >= spaceAbove;
    final spaceOnSide = placeBelow ? spaceBelow : spaceAbove;
    final maxHeight = math.max(spaceOnSide, 0.0);
    if (maxHeight == 0) return null;

    var horizontal = !widget.liftChild
        ? widget.alignment
        : triggerRect.center.dx > screenSize.width / 2 + 1
        ? McPopoverMenuAlignment.end
        : McPopoverMenuAlignment.start;
    final nudge = widget.offset.dx;

    // Flip horizontally only when the requested side genuinely cannot hold the
    // menu and the other side can.
    if (horizontal == McPopoverMenuAlignment.start &&
        triggerRect.left + nudge + width > safe.right &&
        triggerRect.right + nudge - width >= safe.left) {
      horizontal = McPopoverMenuAlignment.end;
    } else if (horizontal == McPopoverMenuAlignment.end &&
        triggerRect.right + nudge - width < safe.left &&
        triggerRect.left + nudge + width <= safe.right) {
      horizontal = McPopoverMenuAlignment.start;
    }

    final double targetX;
    final double followerX;
    final double dx;
    switch (horizontal) {
      case McPopoverMenuAlignment.start:
        targetX = -1;
        followerX = -1;
        final minLeft = safe.left;
        final maxLeft = math.max(minLeft, safe.right - width);
        dx =
            (triggerRect.left + nudge).clamp(minLeft, maxLeft) -
            triggerRect.left;
      case McPopoverMenuAlignment.center:
        targetX = 0;
        followerX = 0;
        final minCenter = safe.left + width / 2;
        final maxCenter = math.max(minCenter, safe.right - width / 2);
        dx =
            (triggerRect.center.dx + nudge).clamp(minCenter, maxCenter) -
            triggerRect.center.dx;
      case McPopoverMenuAlignment.end:
        targetX = 1;
        followerX = 1;
        final minRight = math.min(safe.right, safe.left + width);
        final maxRight = safe.right;
        dx =
            (triggerRect.right + nudge).clamp(minRight, maxRight) -
            triggerRect.right;
    }

    // Scale about the trigger centre projected onto the menu's near edge.
    final menuLeft = switch (horizontal) {
      McPopoverMenuAlignment.start => triggerRect.left + dx,
      McPopoverMenuAlignment.center => triggerRect.center.dx + dx - width / 2,
      McPopoverMenuAlignment.end => triggerRect.right + dx - width,
    };
    final originX = width <= 0
        ? targetX
        : (((triggerRect.center.dx - menuLeft) / width).clamp(0.0, 1.0) * 2 -
              1);

    return _McPopoverGeometry(
      width: width,
      maxHeight: maxHeight,
      offset: Offset(dx, placeBelow ? gap : -gap),
      targetAnchor: Alignment(targetX, placeBelow ? 1 : -1),
      followerAnchor: Alignment(followerX, placeBelow ? -1 : 1),
      scaleOrigin: Alignment(originX, placeBelow ? -1 : 1),
      shiftSign: placeBelow ? -1 : 1,
    );
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final geometry = _geometry!;
    // Opening and closing both rebuild the overlay, so the curve is current.
    final animation = _controller.drive(
      CurveTween(
        curve: _controller.status == AnimationStatus.reverse
            ? _exitCurve
            : widget.animationCurve,
      ),
    );
    Widget panel = _buildPanel(overlayContext, geometry);
    if (_liquid && !_instant) {
      panel = ListenableBuilder(
        listenable: _stretchRevision,
        child: panel,
        builder: (context, child) => OffsetSpringBuilder(
          value: _dragStretch,
          spring: _dragStretch == Offset.zero
              ? McJelly.release
              : GlassSpring.interactive(),
          child: child,
          builder: (context, offset, child) => SpringBuilder(
            value: _touched ? 1 : 0,
            spring: _touched ? McJelly.press : McJelly.release,
            child: child,
            builder: (context, press, child) => RawLiquidStretch(
              stretchPixels: offset,
              pressGrowthPixels: press * _pressGrowth,
              anchorStretch: true,
              child: child!,
            ),
          ),
        ),
      );
    }
    final overlay = SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: _onBarrierTap,
              child: widget.liftChild
                  ? Semantics(
                      label: Localizations.of<MaterialLocalizations>(
                        overlayContext,
                        MaterialLocalizations,
                      )?.modalBarrierDismissLabel,
                      onTap: _close,
                      onDismiss: _close,
                      child: _buildBlur(overlayContext),
                    )
                  : ColoredBox(
                      color: widget.barrierColor ?? const Color(0x00000000),
                    ),
            ),
          ),
          if (widget.liftChild) _buildLiftedChild(),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: geometry.targetAnchor,
            followerAnchor: geometry.followerAnchor,
            offset: geometry.offset,
            child: IgnorePointer(
              ignoring: _closing,
              child: ExcludeSemantics(
                excluding: _closing,
                child: Focus(
                  focusNode: _menuFocus,
                  skipTraversal: true,
                  onKeyEvent: _onMenuKey,
                  child: _instant
                      ? panel
                      : McGlassFadeTransition(
                          opacity: animation,
                          child: AnimatedBuilder(
                            animation: _geometryController,
                            child: panel,
                            builder: (context, child) {
                              final t = _geometryController.value;
                              if (_liquid) {
                                return McJellyTransform(
                                  value: t,
                                  velocity: _geometryController.isAnimating
                                      ? _geometryController.velocity
                                      : 0,
                                  from: _liquidEnterScale,
                                  alignment: geometry.scaleOrigin,
                                  child: child!,
                                );
                              }
                              return Transform.translate(
                                offset: Offset(
                                  0,
                                  geometry.shiftSign * _enterShift * (1 - t),
                                ),
                                child: Transform.scale(
                                  scale: _enterScale + (1 - _enterScale) * t,
                                  alignment: geometry.scaleOrigin,
                                  child: child,
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!widget.liftChild) return overlay;
    // The page is blurred, so screen readers should not wander into it.
    return BlockSemantics(blocking: !_closing, child: overlay);
  }

  Widget _buildBlur(BuildContext context) {
    final color =
        widget.barrierColor ??
        (context.mc.brightness == Brightness.dark
            ? const Color(0x66000000)
            : const Color(0x29000000));
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_controller.value);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10 * t, sigmaY: 10 * t),
          child: ColoredBox(color: color.withValues(alpha: color.a * t)),
        );
      },
    );
  }

  Widget _buildLiftedChild() {
    final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.isEmpty) {
      return const SizedBox.shrink();
    }
    final size = box.size;
    return CompositedTransformFollower(
      link: _layerLink,
      showWhenUnlinked: false,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: ExcludeFocus(
            child: AnimatedBuilder(
              animation: _geometryController,
              builder: (context, child) => Transform.scale(
                scale:
                    1 +
                    _geometryController.value * _liftGrowth / size.longestSide,
                child: child,
              ),
              child: SizedBox.fromSize(
                size: size,
                child: Material(
                  type: MaterialType.transparency,
                  child: _childThemes!.wrap(widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context, _McPopoverGeometry geometry) {
    final m = context.mc;
    final borderRadius = BorderRadius.circular(widget.radius);
    final side = BorderSide(
      color: widget.borderColor ?? m.border.withValues(alpha: 0.4),
      width: 0.5,
    );

    while (_rowKeys.length < widget.items.length) {
      _rowKeys.add(GlobalKey());
    }
    final rowRadius = _liquid
        ? math.max(
            McRadii.navigation,
            widget.radius + _liquidExtraRadius - widget.padding.vertical / 2,
          )
        : McRadii.navigation;
    final rows = List.generate(widget.items.length, (index) {
      final item = widget.items[index];
      final row = _McPopoverMenuRow(
        key: _rowKeys[index],
        label: item.label,
        icon: item.icon,
        iconColor: item.iconColor,
        selected:
            widget.selectedValue != null && item.value == widget.selectedValue,
        highlighted: _activeIndex == index && _highlight == null,
        emphasized: item.isDefault,
        showCheckmark: widget.showCheckmark,
        destructive: item.isDestructive,
        enabled: item.enabled && widget.enabled,
        minHeight: widget.itemHeight,
        radius: rowRadius,
        fillsOnPress: !_liquid,
        fillsSelection: !_liquid || !widget.showCheckmark,
        onTap: () => _select(item),
      );
      if (_instant) return row;
      final begin = _rowStaggerMs * math.min(index, _rowStaggerMaxRows - 1);
      final total = _rowsDuration.inMilliseconds;
      final reveal = _rowsController.drive(
        CurveTween(
          curve: Interval(
            begin / total,
            math.min(1.0, (begin + _rowDurationMs) / total),
            curve: _rowCurve,
          ),
        ),
      );
      return AnimatedBuilder(
        animation: reveal,
        child: row,
        builder: (context, child) {
          final t = reveal.value.clamp(0.0, 1.0);
          if (t >= 1) return child!;
          return Opacity(
            opacity: t,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 3 * (1 - t),
                sigmaY: 3 * (1 - t),
              ),
              child: child,
            ),
          );
        },
      );
    });

    final content = Listener(
      key: _panelKey,
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        if (_selectionPointer != null) return;
        _selectionPointer = event.pointer;
        _pointerStart = event.position;
        _dragging = false;
        _scrolling = false;
        if (_liquid) {
          _activeIndex = null;
          _updateDrag(event.position);
          _entry?.markNeedsBuild();
        }
      },
      onPointerMove: _onSelectionMove,
      onPointerUp: (event) {
        if (_selectionPointer != event.pointer) return;
        if (_dragging && !_scrolling) _updateDrag(event.position);
        _endDrag();
      },
      onPointerCancel: (event) {
        if (_selectionPointer == event.pointer) _cancelDrag();
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (_selectionPointer != null &&
              (notification.scrollDelta ?? 0) != 0) {
            _scrolling = true;
            _activeIndex = null;
            _highlight = null;
            _entry?.markNeedsBuild();
          }
          return false;
        },
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: geometry.maxHeight),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false, overscroll: false),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: widget.padding,
              child: Stack(
                key: _rowsKey,
                children: [
                  if (_liquid)
                    Positioned.fill(
                      child: McMenuHighlight(
                        row: _highlight,
                        color: McGlass.contentFillOf(context),
                        radius: rowRadius,
                        animate: !_instant,
                      ),
                    ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: rows,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final shadows =
        widget.shadows ??
        <BoxShadow>[
          // Liquid Glass draws its own shadow outside the panel; one painted
          // here would show through it.
          if (!_liquid)
            BoxShadow(
              color: Colors.black.withValues(
                alpha: m.brightness == Brightness.dark ? 0.42 : 0.16,
              ),
              blurRadius: 28,
              spreadRadius: -4,
              offset: const Offset(0, 10),
            ),
        ];

    // Text inside an overlay is not under a Material / Scaffold, so provide a
    // sane default instead of Flutter's yellow debug underline.
    final surface = DefaultTextStyle(
      style: TextStyle(
        color: m.foreground,
        fontSize: 15,
        decoration: TextDecoration.none,
      ),
      child: McGlass(
        radius: _liquid ? widget.radius + _liquidExtraRadius : widget.radius,
        side: side,
        blurSigma: 22,
        color: widget.backgroundColor ?? m.card.withValues(alpha: 0.94),
        child: content,
      ),
    );

    return SizedBox(
      width: geometry.width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: shadows,
        ),
        child: surface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final interactive =
        widget.enabled &&
        widget.items.isNotEmpty &&
        (widget.openOnTap || widget.openOnLongPress);
    // A lifted child keeps its own role and focus; the menu is an extra on it.
    return Semantics(
      button: widget.liftChild ? null : true,
      enabled: widget.liftChild ? null : widget.enabled,
      child: CompositedTransformTarget(
        link: _layerLink,
        child: FocusableActionDetector(
          enabled: interactive && !widget.liftChild,
          focusNode: _triggerFocus,
          onShowFocusHighlight: (value) =>
              setState(() => _showTriggerFocus = value),
          mouseCursor: interactive
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: interactive && widget.openOnTap ? _toggle : null,
            onLongPressStart: interactive && widget.openOnLongPress
                ? (_) {
                    _toggle();
                    _dragging = _entry != null && !_closing;
                  }
                : null,
            onLongPressMoveUpdate: interactive && widget.openOnLongPress
                ? (details) => _updateDrag(details.globalPosition)
                : null,
            onLongPressEnd: interactive && widget.openOnLongPress
                ? (details) {
                    _updateDrag(details.globalPosition);
                    _endDrag();
                  }
                : null,
            onLongPressCancel: interactive && widget.openOnLongPress
                ? _cancelDrag
                : null,
            child: DecoratedBox(
              key: _triggerKey,
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(McRadii.navigation),
                border: _showTriggerFocus
                    ? Border.all(color: context.mc.primary, width: 2)
                    : null,
              ),
              child: widget.liftChild
                  ? Opacity(
                      opacity: _entry == null ? 1 : 0,
                      child: widget.child,
                    )
                  : widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Resolved overlay placement for an open menu.
@immutable
class _McPopoverGeometry {
  const _McPopoverGeometry({
    required this.width,
    required this.maxHeight,
    required this.offset,
    required this.targetAnchor,
    required this.followerAnchor,
    required this.scaleOrigin,
    required this.shiftSign,
  });

  final double width;
  final double maxHeight;
  final Offset offset;
  final Alignment targetAnchor;
  final Alignment followerAnchor;
  final Alignment scaleOrigin;

  /// Entry shift direction: -1 when opening downwards, 1 when flipped up.
  final double shiftSign;
}

class _McPopoverMenuRow extends StatefulWidget {
  const _McPopoverMenuRow({
    super.key,
    required this.label,
    required this.selected,
    required this.highlighted,
    required this.emphasized,
    required this.fillsOnPress,
    required this.fillsSelection,
    required this.showCheckmark,
    required this.destructive,
    required this.enabled,
    required this.minHeight,
    required this.radius,
    required this.onTap,
    this.icon,
    this.iconColor,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool selected;
  final bool highlighted;
  final bool emphasized;

  /// False when a [McMenuHighlight] behind the rows shows the press.
  final bool fillsOnPress;

  /// False where the checkmark alone marks the selected row.
  final bool fillsSelection;
  final bool showCheckmark;
  final bool destructive;
  final bool enabled;
  final double minHeight;
  final double radius;
  final VoidCallback onTap;

  @override
  State<_McPopoverMenuRow> createState() => _McPopoverMenuRowState();
}

class _McPopoverMenuRowState extends State<_McPopoverMenuRow> {
  bool _hovered = false;
  bool _pressed = false;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final enabled = widget.enabled;
    final foreground = !enabled
        ? m.tertiaryLabel
        : widget.destructive
        ? m.destructive
        : m.foreground;
    final iconColor = widget.iconColor ?? foreground;

    final Color background;
    if (!enabled) {
      background = const Color(0x00000000);
    } else if ((_pressed && widget.fillsOnPress) || widget.highlighted) {
      background = m.selectionFill;
    } else if (widget.selected && widget.fillsSelection) {
      background = m.primary.withValues(alpha: _hovered ? 0.16 : 0.10);
    } else if (_hovered) {
      background = m.selectionFill;
    } else {
      background = const Color(0x00000000);
    }

    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: enabled ? widget.onTap : null,
          child: Container(
            constraints: BoxConstraints(minHeight: widget.minHeight),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: ShapeDecoration(
              color: background,
              shape: McSmoothCorners.shape(
                BorderRadius.circular(widget.radius),
                side: widget.highlighted
                    ? BorderSide(color: m.primary, width: 2)
                    : BorderSide.none,
              ),
            ),
            child: Row(
              children: <Widget>[
                if (widget.icon != null) ...<Widget>[
                  Icon(widget.icon, size: 18, color: iconColor),
                  const SizedBox(width: 11),
                ],
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: widget.selected || widget.emphasized
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: foreground,
                      letterSpacing: -0.2,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                if (widget.showCheckmark) ...<Widget>[
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 18,
                    child: widget.selected
                        ? Icon(
                            CupertinoIcons.checkmark,
                            size: 16,
                            color: widget.destructive
                                ? m.destructive
                                : m.primary,
                          )
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

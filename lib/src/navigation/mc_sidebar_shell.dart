import 'package:material_ui/material_ui.dart';

import '../motion/mc_haptics.dart';
import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';

/// Controls sidebar visibility from a toolbar or another part of the window.
///
/// The owner creates and disposes the controller. Dragging the sidebar closed
/// updates [isVisible] and notifies listeners as well.
class McSidebarController extends ChangeNotifier {
  // Keep the public constructor parameter separate from the private field.
  // ignore: prefer_initializing_formals
  McSidebarController({bool isVisible = true}) : _isVisible = isVisible;

  bool _isVisible;
  bool get isVisible => _isVisible;

  void show() => _setVisible(true);
  void hide() => _setVisible(false);
  void toggle() => _setVisible(!_isVisible);

  void _setVisible(bool value) {
    if (_isVisible == value) return;
    _isVisible = value;
    notifyListeners();
  }
}

/// Desktop layout with a resizable left sidebar and an expanded content pane.
///
/// Visibility transitions are driven by Apple's critically damped spring
/// ([McMotion.appleStandard]) and honor reduce-motion settings. Dragging past
/// [minWidth] applies progressive rubber-band resistance; dragging 90px past
/// [minWidth] collapses the sidebar with haptic feedback. Drag the left edge
/// to open it again. The parent must provide a bounded width and height.
class McSidebarShell extends StatefulWidget {
  const McSidebarShell({
    super.key,
    required this.sidebar,
    required this.child,
    this.toolbar,
    this.controller,
    this.initialWidth = 220,
    this.minWidth = 180,
    this.maxWidth = 280,
  }) : assert(minWidth > 0 && minWidth < double.infinity),
       assert(maxWidth >= minWidth && maxWidth < double.infinity),
       assert(initialWidth >= minWidth && initialWidth <= maxWidth);

  final Widget sidebar;
  final Widget child;

  /// A toolbar above the content pane, alongside the sidebar.
  final PreferredSizeWidget? toolbar;
  final McSidebarController? controller;
  final double initialWidth;
  final double minWidth;
  final double maxWidth;

  @override
  State<McSidebarShell> createState() => _McSidebarShellState();
}

class _McSidebarShellState extends State<McSidebarShell>
    with SingleTickerProviderStateMixin {
  static const double _collapseThreshold = 90.0;

  late double _expandedWidth = widget.initialWidth;
  late bool _visible = widget.controller?.isVisible ?? true;
  late final AnimationController _widthController =
      AnimationController.unbounded(
        vsync: this,
        value: _visible ? _expandedWidth : 0.0,
      );

  bool _dragging = false;
  double _dragStartWidth = 0;
  double _dragStartX = 0;

  double get _currentWidth =>
      _widthController.value.clamp(0.0, widget.maxWidth);

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onVisibilityChanged);
  }

  void _onVisibilityChanged() {
    final nextVisible = widget.controller!.isVisible;
    if (_visible == nextVisible) return;
    _visible = nextVisible;
    _animateToTarget(nextVisible ? _expandedWidth : 0.0);
  }

  void _animateToTarget(double target, {double? velocity}) {
    final reduced = McMotion.reduceMotionOf(context);
    McMotion.springTo(
      _widthController,
      target,
      spring: McMotion.appleStandard,
      velocity: velocity,
      tolerance: McMotion.appleStandardTolerance,
      reduceMotion: reduced,
    );
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onVisibilityChanged);
    _widthController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant McSidebarShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onVisibilityChanged);
      widget.controller?.addListener(_onVisibilityChanged);
      final nextVisible = widget.controller?.isVisible ?? _visible;
      if (nextVisible != _visible) {
        _visible = nextVisible;
        _animateToTarget(_visible ? _expandedWidth : 0.0);
      }
    }
    _expandedWidth = _expandedWidth.clamp(widget.minWidth, widget.maxWidth);
    if (_visible && !_dragging) {
      _widthController.value = _widthController.value.clamp(
        widget.minWidth,
        widget.maxWidth,
      );
    }
  }

  void _handleDragStart(DragStartDetails details) {
    _dragging = true;
    _widthController.stop();
    _dragStartWidth = _currentWidth;
    _dragStartX = details.globalPosition.dx;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final rawWidth = _dragStartWidth + details.globalPosition.dx - _dragStartX;
    final nextVisible = rawWidth >= widget.minWidth - _collapseThreshold;

    if (nextVisible != _visible) {
      _visible = nextVisible;
      McHaptics.selection();
      widget.controller?._setVisible(_visible);
    }

    if (!_visible) {
      _widthController.value = 0.0;
      return;
    }

    if (rawWidth < widget.minWidth) {
      // Subtle rubber-band resistance between minWidth and collapse point.
      _expandedWidth = widget.minWidth;
      final overshoot = rawWidth - widget.minWidth;
      final resisted = McMotion.rubberBand(
        overshoot,
        _collapseThreshold,
        constant: 0.12,
      );
      _widthController.value = (widget.minWidth + resisted).clamp(
        0.0,
        widget.minWidth,
      );
    } else {
      final clamped = rawWidth.clamp(widget.minWidth, widget.maxWidth);
      _expandedWidth = clamped;
      _widthController.value = clamped;
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    _dragging = false;
    final target = _visible ? _expandedWidth : 0.0;
    if ((_widthController.value - target).abs() > 0.5) {
      _animateToTarget(target, velocity: details.primaryVelocity ?? 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.mc.groupedBackground,
      child: AnimatedBuilder(
        animation: _widthController,
        builder: (context, child) {
          final currentWidth = _currentWidth;
          final showSidebar = currentWidth > 0.5;
          final cursor = !_visible || currentWidth <= widget.minWidth + 0.5
              ? SystemMouseCursors.resizeRight
              : currentWidth >= widget.maxWidth - 0.5
              ? SystemMouseCursors.resizeLeft
              : SystemMouseCursors.resizeColumn;

          return Stack(
            fit: StackFit.expand,
            children: [
              Row(
                children: [
                  if (showSidebar)
                    ClipRect(
                      child: SizedBox(
                        width: currentWidth,
                        child: OverflowBox(
                          alignment: AlignmentDirectional.centerEnd,
                          minWidth: _expandedWidth,
                          maxWidth: _expandedWidth,
                          child: widget.sidebar,
                        ),
                      ),
                    ),
                  Expanded(child: child!),
                ],
              ),
              Positioned(
                top: 0,
                bottom: 0,
                left: (currentWidth - 6).clamp(0.0, double.infinity),
                width: 12,
                child: MouseRegion(
                  cursor: cursor,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragStart: _handleDragStart,
                    onHorizontalDragUpdate: _handleDragUpdate,
                    onHorizontalDragEnd: _handleDragEnd,
                  ),
                ),
              ),
            ],
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.toolbar != null)
              SizedBox(
                height: widget.toolbar!.preferredSize.height,
                child: widget.toolbar,
              ),
            Expanded(child: widget.child),
          ],
        ),
      ),
    );
  }
}

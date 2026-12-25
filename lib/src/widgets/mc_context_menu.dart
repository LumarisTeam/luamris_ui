import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_haptics.dart';
import '../theme/mc_glass.dart';
import '../theme/mc_radii.dart';
import 'mc_popover_menu.dart';

/// A single action entry in [McContextMenu].
@immutable
class McContextMenuAction {
  const McContextMenuAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
    this.isDefault = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool isDestructive;
  final bool isDefault;
}

/// A Cupertino context menu with a size-stable preview and anchored secondary
/// click actions. The preview preserves the source layout, including children
/// that expand to their parent's width.
///
/// With Liquid Glass it opens a glass menu next to the raised [child] instead.
/// Keep holding and slide onto an action, then release to run it.
class McContextMenu extends StatefulWidget {
  const McContextMenu({
    super.key,
    required this.actions,
    required this.child,
    this.enableHapticFeedback = true,
  }) : assert(
         actions.length > 0,
         'McContextMenu requires at least one action.',
       );

  final List<McContextMenuAction> actions;
  final Widget child;
  final bool enableHapticFeedback;

  @override
  State<McContextMenu> createState() => _McContextMenuState();
}

class _McContextMenuState extends State<McContextMenu> {
  final _sourceKey = GlobalKey();
  Size? _sourceSize;

  // Capture synchronously before CupertinoContextMenu inserts its overlay.
  // A LayoutBuilder inside that overlay would measure the preview constraints,
  // rather than the original card's constraints.
  void _captureSize() {
    final box = _sourceKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) _sourceSize = box.size;
  }

  List<McContextMenuAction> get _orderedActions => [
    ...widget.actions.where((action) => !action.isDestructive),
    ...widget.actions.where((action) => action.isDestructive),
  ];

  List<Widget> _actions(BuildContext menuContext) => [
    for (final action in _orderedActions)
      CupertinoContextMenuAction(
        isDestructiveAction: action.isDestructive,
        isDefaultAction: action.isDefault,
        trailingIcon: action.icon,
        onPressed: () {
          Navigator.of(menuContext, rootNavigator: true).pop();
          action.onPressed();
        },
        child: Text(action.label),
      ),
  ];

  Future<void> _showSecondaryMenu(TapDownDetails details) async {
    if (widget.enableHapticFeedback) McHaptics.light();
    final themes = InheritedTheme.capture(
      from: context,
      to: Navigator.of(context, rootNavigator: true).context,
    );
    await showCupertinoDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: CupertinoColors.transparent,
      builder: (menuContext) => themes.wrap(
        CustomSingleChildLayout(
          delegate: _McMenuPosition(
            details.globalPosition,
            MediaQuery.paddingOf(menuContext),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(McRadii.navigation),
            child: CupertinoPopupSurface(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _actions(menuContext),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiquid() {
    final actions = _orderedActions;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: _showSecondaryMenu,
      child: McPopoverMenu<McContextMenuAction>(
        openOnTap: false,
        openOnLongPress: true,
        liftChild: true,
        enableHapticFeedback: widget.enableHapticFeedback,
        width: 250,
        offset: const Offset(0, 14),
        showCheckmark: false,
        items: [
          for (final action in actions)
            McPopoverMenuItem(
              value: action,
              label: action.label,
              icon: action.icon,
              isDestructive: action.isDestructive,
              isDefault: action.isDefault,
            ),
        ],
        onSelected: (action) => action.onPressed(),
        child: widget.child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (McGlassTheme.isLiquid(context)) return _buildLiquid();
    final preview = InheritedTheme.captureAll(context, widget.child);
    return Listener(
      key: _sourceKey,
      onPointerDown: (_) => _captureSize(),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onSecondaryTapDown: _showSecondaryMenu,
        child: CupertinoContextMenu.builder(
          enableHapticFeedback: widget.enableHapticFeedback,
          actions: _actions(context),
          builder: (previewContext, animation) {
            final size = _sourceSize;
            if (animation.isDismissed) return widget.child;
            // Block child taps/focus in the preview overlay while keeping hit
            // testing enabled for CupertinoContextMenu's drag-to-dismiss.
            final nonInteractivePreview = AbsorbPointer(
              child: ExcludeFocus(child: preview),
            );
            if (size == null) return nonInteractivePreview;
            // The default preview uses an unconstrained FittedBox child. Give
            // expanding cards finite bounds, and never grow a full-width card
            // beyond its original inset. Smaller viewports can scale it down.
            return FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox.fromSize(
                size: size,
                child: nonInteractivePreview,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _McMenuPosition extends SingleChildLayoutDelegate {
  const _McMenuPosition(this.position, this.padding);

  final Offset position;
  final EdgeInsets padding;
  static const _inset = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final width = (constraints.maxWidth - padding.horizontal - 2 * _inset)
        .clamp(0.0, 250.0);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: (constraints.maxHeight - padding.vertical - 2 * _inset).clamp(
        0.0,
        double.infinity,
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    position.dx.clamp(
      padding.left + _inset,
      size.width - padding.right - _inset - childSize.width,
    ),
    position.dy.clamp(
      padding.top + _inset,
      size.height - padding.bottom - _inset - childSize.height,
    ),
  );

  @override
  bool shouldRelayout(_McMenuPosition oldDelegate) =>
      position != oldDelegate.position || padding != oldDelegate.padding;
}

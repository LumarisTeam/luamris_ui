import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_haptics.dart';
import '../theme/mc_context.dart';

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

/// An Apple HIG context menu that wraps [CupertinoContextMenu] (800 ms long
/// press, `1.02× → 1.15×` lift, 250pt translucent menu sheet) and also responds
/// to desktop secondary-click (right click) with a native action sheet /
/// popup menu.
class McContextMenu extends StatelessWidget {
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

  Future<void> _showSecondaryMenu(BuildContext context) async {
    final m = context.mc;
    if (enableHapticFeedback) McHaptics.light();
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        actions: [
          for (final action in actions)
            CupertinoActionSheetAction(
              isDestructiveAction: action.isDestructive,
              isDefaultAction: action.isDefault,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                action.onPressed();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (action.icon != null) ...[
                    Icon(
                      action.icon,
                      size: 18,
                      color: action.isDestructive
                          ? m.destructive
                          : m.foreground,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(action.label),
                ],
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menu = CupertinoContextMenu(
      enableHapticFeedback: enableHapticFeedback,
      actions: [
        for (final action in actions)
          CupertinoContextMenuAction(
            isDestructiveAction: action.isDestructive,
            isDefaultAction: action.isDefault,
            trailingIcon: action.icon,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
              action.onPressed();
            },
            child: Text(action.label),
          ),
      ],
      child: child,
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTap: () => _showSecondaryMenu(context),
      child: menu,
    );
  }
}

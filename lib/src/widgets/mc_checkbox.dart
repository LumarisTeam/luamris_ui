import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';

/// Round iOS-style check mark with a 44pt touch target.
///
/// Can be focused, and toggled with Space or Enter.
class McCheckbox extends StatefulWidget {
  const McCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;

  /// Null disables the check mark.
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  State<McCheckbox> createState() => _McCheckboxState();
}

class _McCheckboxState extends State<McCheckbox> {
  bool _focused = false;

  void _toggle() => widget.onChanged?.call(!widget.value);

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final value = widget.value;
    final enabled = widget.onChanged != null;
    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: enabled,
        label: widget.semanticLabel,
        child: FocusableActionDetector(
          enabled: enabled,
          mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onShowFocusHighlight: (focused) => setState(() => _focused = focused),
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _toggle(),
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _toggle : null,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: _focused
                        ? Border.all(
                            color: m.primary,
                            width: 2,
                            strokeAlign: BorderSide.strokeAlignOutside,
                          )
                        : null,
                  ),
                  child: AnimatedSwitcher(
                    duration: McMotion.reduceMotionOf(context)
                        ? Duration.zero
                        : McMotion.fast,
                    child: Icon(
                      value
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.circle,
                      key: ValueKey(value),
                      size: 24,
                      color: !enabled
                          ? m.tertiaryLabel
                          : value
                          ? m.primary
                          : m.secondaryLabel,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

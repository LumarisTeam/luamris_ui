import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_jelly.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import 'mc_capsule_button.dart';

/// Action sheet for `showCupertinoModalPopup`, with the same parameters as
/// [CupertinoActionSheet].
///
/// Draws a floating Liquid Glass panel with capsule actions, or a
/// [CupertinoActionSheet] when Liquid Glass is unavailable. Use
/// [McActionSheetAction] for its actions.
class McActionSheet extends StatelessWidget {
  const McActionSheet({
    super.key,
    this.title,
    this.message,
    this.actions = const [],
    this.cancelButton,
  });

  final Widget? title;
  final Widget? message;
  final List<Widget> actions;
  final Widget? cancelButton;

  static const double _gap = 8;
  static const double _padding = 16;

  @override
  Widget build(BuildContext context) {
    if (!McGlassTheme.isLiquid(context)) {
      return CupertinoActionSheet(
        title: title,
        message: message,
        actions: actions,
        cancelButton: cancelButton,
      );
    }

    final m = context.mc;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;
    return Semantics(
      namesRoute: true,
      scopesRoute: true,
      explicitChildNodes: true,
      label: CupertinoLocalizations.of(context).alertDialogLabel,
      child: SafeArea(
        minimum: const EdgeInsets.all(_gap),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 420, maxHeight: maxHeight),
          child: McJellyPop(
            from: 0.9,
            alignment: Alignment.bottomCenter,
            child: McGlass(
              radius: 34,
              color: m.surfaceRaised,
              density: McGlassDensity.sheet,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      // The padding is inside, so a pressed capsule can swell
                      // without being clipped.
                      padding: const EdgeInsets.all(_padding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (title case final title?)
                            _header(title, m.foreground, 17, FontWeight.w600),
                          if (message case final message?)
                            _header(
                              message,
                              m.foreground.withValues(alpha: 0.72),
                              14,
                              FontWeight.w400,
                            ),
                          if (title != null || message != null)
                            const SizedBox(height: _gap),
                          for (final (index, action) in actions.indexed) ...[
                            if (index > 0) const SizedBox(height: _gap),
                            action,
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (cancelButton case final cancel?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        _padding,
                        0,
                        _padding,
                        _padding,
                      ),
                      child: cancel,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(Widget child, Color color, double size, FontWeight weight) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
        child: DefaultTextStyle(
          style: TextStyle(
            color: color,
            fontSize: size,
            height: 1.35,
            fontWeight: weight,
            decoration: TextDecoration.none,
          ),
          textAlign: TextAlign.center,
          child: child,
        ),
      );
}

/// An action of [McActionSheet], with the same parameters as
/// [CupertinoActionSheetAction].
class McActionSheetAction extends StatelessWidget {
  const McActionSheetAction({
    super.key,
    required this.onPressed,
    required this.child,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  final VoidCallback onPressed;
  final Widget child;
  final bool isDefaultAction;
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) => McGlassTheme.isLiquid(context)
      ? McCapsuleButton(
          onPressed: onPressed,
          role: isDestructiveAction
              ? McCapsuleRole.destructive
              : McCapsuleRole.neutral,
          fontWeight: isDefaultAction ? FontWeight.w600 : FontWeight.w500,
          child: child,
        )
      : CupertinoActionSheetAction(
          onPressed: onPressed,
          isDefaultAction: isDefaultAction,
          isDestructiveAction: isDestructiveAction,
          child: child,
        );
}

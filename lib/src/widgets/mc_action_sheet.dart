import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_haptics.dart';
import '../motion/mc_jelly.dart';
import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import '../theme/mc_spacing.dart';
import 'mc_capsule_button.dart';

/// One choice of [showMcActionSheet].
@immutable
class McActionSheetOption<T extends Object> {
  const McActionSheetOption({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.isDestructive = false,
    this.isDefault = false,
  });

  /// Returned by [showMcActionSheet] when this option is chosen.
  final T value;
  final String label;

  /// Drawn before the label.
  final IconData? icon;

  /// Defaults to the color of the label.
  final Color? iconColor;

  /// Draws the option in red.
  final bool isDestructive;

  /// Draws the label semibold.
  final bool isDefault;
}

/// Shows an action sheet and returns the value of the chosen option, or null
/// when the sheet was dismissed.
///
/// Null never stands for an option, which is why [T] is not nullable. For a
/// "none" option, wrap the value in a record such as `({Tag? tag})`.
///
/// Pass [selectedValue] for a single choice: the option equal to it is drawn in
/// the primary color with a check mark. Leave it null for a list of actions.
///
/// The sheet takes the theme and [McGlassTheme] of [context], also when the
/// root navigator is outside of them. [cancelText] defaults to
/// [CupertinoLocalizations.cancelButtonLabel]. Use [McActionSheet] with
/// `showCupertinoModalPopup` for custom rows.
///
/// ```dart
/// final action = await showMcActionSheet(
///   context: context,
///   title: '帖子',
///   options: const [
///     McActionSheetOption(value: PostAction.share, label: '分享'),
///     McActionSheetOption(
///       value: PostAction.delete,
///       label: '删除',
///       isDestructive: true,
///     ),
///   ],
/// );
/// switch (action) {
///   case PostAction.share: ...
///   case PostAction.delete: ...
///   case null: break;
/// }
/// ```
Future<T?> showMcActionSheet<T extends Object>({
  required BuildContext context,
  String? title,
  String? message,
  required List<McActionSheetOption<T>> options,
  T? selectedValue,
  String? cancelText,
  bool useRootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final localizations = CupertinoLocalizations.of(context);
  final cancelLabel = cancelText ?? localizations.cancelButtonLabel;

  return navigator.push<T>(
    _McActionSheetRoute<T>(
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierLabel: localizations.modalBarrierDismissLabel,
      barrierColor: CupertinoDynamicColor.resolve(
        kCupertinoModalBarrierColor,
        context,
      ),
      builder: (sheetContext) {
        final navigator = Navigator.of(sheetContext);
        return McActionSheet(
          title: title == null ? null : Text(title),
          message: message == null ? null : Text(message),
          actions: [
            for (final option in options)
              McActionSheetAction(
                isDefaultAction: option.isDefault,
                isDestructiveAction:
                    option.isDestructive && option.value != selectedValue,
                onPressed: () {
                  if (option.isDestructive) McHaptics.medium();
                  navigator.pop(option.value);
                },
                child: _McOptionLabel(
                  option: option,
                  selected: selectedValue == null
                      ? null
                      : option.value == selectedValue,
                ),
              ),
          ],
          cancelButton: McActionSheetAction(
            isDefaultAction: true,
            onPressed: navigator.pop,
            child: Text(cancelLabel),
          ),
        );
      },
    ),
  );
}

/// Popup route that carries the look of the calling context, and fades instead
/// of sliding when motion is reduced.
class _McActionSheetRoute<T> extends CupertinoModalPopupRoute<T> {
  _McActionSheetRoute({
    required this.themes,
    required super.builder,
    required super.barrierLabel,
    required super.barrierColor,
  });

  /// Includes the [McGlassTheme]. Themes above the navigator stay live.
  final CapturedThemes themes;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final page = super.buildPage(context, animation, secondaryAnimation);
    return themes.wrap(
      Builder(
        builder: (context) {
          final m = context.mc;
          final cupertino = CupertinoTheme.of(context)
              .copyWith(brightness: m.brightness, primaryColor: m.primary);
          return CupertinoTheme(
            data: cupertino,
            // Replaces the text style around the caller, which may limit
            // lines, and the warning style of a MaterialApp.
            child: DefaultTextStyle(
              style: cupertino.textTheme.textStyle,
              child: page,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (McMotion.reduceMotionOf(context)) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: themes.wrap(
          McGlassFadeTransition(opacity: animation, child: child),
        ),
      );
    }
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

/// Icon, label and check mark of an option, in the text style of its action.
class _McOptionLabel extends StatelessWidget {
  const _McOptionLabel({required this.option, required this.selected});

  static const double _iconSize = 20;

  final McActionSheetOption<Object> option;

  /// Null outside of a single choice.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final style = DefaultTextStyle.of(context).style.merge(switch (selected) {
      true => TextStyle(color: m.primary, fontWeight: FontWeight.w600),
      // Frosted actions are primary by default, like the selected option.
      false when !option.isDestructive => TextStyle(color: m.foreground),
      _ => null,
    });
    // Both sides are as wide, so the label stays centered.
    Widget side({required bool checked}) => SizedBox(
      width: _iconSize + McSpacing.xs,
      child: checked
          ? Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Icon(
                CupertinoIcons.check_mark,
                size: _iconSize,
                color: style.color,
              ),
            )
          : null,
    );

    return Semantics(
      selected: selected,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected != null) side(checked: false),
          if (option.icon case final icon?) ...[
            Icon(icon, size: _iconSize, color: option.iconColor ?? style.color),
            const SizedBox(width: McSpacing.xs),
          ],
          Flexible(child: Text(option.label, style: style)),
          if (selected case final selected?) side(checked: selected),
        ],
      ),
    );
  }
}

/// Action sheet for `showCupertinoModalPopup`, with the same parameters as
/// [CupertinoActionSheet]. For a plain list of choices, use
/// [showMcActionSheet].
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

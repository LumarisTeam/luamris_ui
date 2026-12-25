import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/mc_haptics.dart';
import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';
import 'mc_section_rows.dart';

/// A list-tile row with optional leading, title, subtitle, trailing, and tap
/// handling.
///
/// Supports the full iOS-style row API: selection fill, disabled state, a
/// built-in chevron, long-press, custom corner radius, and custom text
/// styles. Interactive rows highlight immediately on press and fade out cleanly
/// on release (Cupertino-style, without a Material ink ripple).
/// Place rows inside a `McSection` to build inset-grouped lists. Rows there use
/// the 17pt title and taller padding of iOS 26 lists, 20pt icons, and grey 17pt
/// text for a value in [trailing].
class McListTile extends StatelessWidget {
  const McListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.contentPadding,
    this.borderRadius,
    this.enabled = true,
    this.selected = false,
    this.showChevron = false,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.selectedBackgroundColor,
    @Deprecated('Use contentPadding instead.') this.padding,
    @Deprecated('Use titleTextStyle instead.') this.titleStyle,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Padding around the row. Defaults to 16 horizontal and 14/10 vertical
  /// (the smaller vertical value is used when a subtitle is present).
  final EdgeInsetsGeometry? contentPadding;

  /// Corner radius of the row. Defaults to square inside a section, whose card
  /// clips the row, and to [McRadii.cardBorder] (18) elsewhere.
  final BorderRadiusGeometry? borderRadius;

  final bool enabled;
  final bool selected;
  final bool showChevron;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final Color? selectedBackgroundColor;

  /// Legacy padding parameter. Prefer [contentPadding].
  @Deprecated('Use contentPadding instead.')
  final EdgeInsets? padding;

  /// Legacy title style parameter. Prefer [titleTextStyle].
  @Deprecated('Use titleTextStyle instead.')
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final inSection = McSectionScope.contains(context);
    final borderRadius =
        this.borderRadius ??
        (inSection ? BorderRadius.zero : McRadii.cardBorder);
    // ignore: deprecated_member_use_from_same_package
    final legacyPadding = padding;
    // ignore: deprecated_member_use_from_same_package
    final legacyTitleStyle = titleStyle;

    final effectivePadding =
        contentPadding ??
        legacyPadding ??
        EdgeInsets.symmetric(
          horizontal: 16,
          vertical: inSection || subtitle == null ? 14 : 10,
        );

    final effectiveTitleStyle = TextStyle(
      fontSize: inSection ? 17 : 16,
      color: enabled ? m.foreground : m.tertiaryLabel,
    ).merge(titleTextStyle ?? legacyTitleStyle);

    final effectiveSubtitleStyle = TextStyle(
      fontSize: 13,
      color: enabled ? m.secondaryLabel : m.tertiaryLabel,
    ).merge(subtitleTextStyle);

    final effectiveTrailing =
        trailing ??
        (showChevron
            ? Icon(
                CupertinoIcons.chevron_right,
                size: 18,
                color: m.tertiaryLabel,
              )
            : null);

    final resolvedRadius = McSmoothCorners.resolve(context, borderRadius);
    final shape = McSmoothCorners.shape(borderRadius);

    final backgroundColor = selected
        ? (selectedBackgroundColor ?? m.selectionFill)
        : Colors.transparent;

    final effectiveMinHeight = subtitle == null
        ? McSpacing.minTouchTarget
        : 48.0;

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: effectiveMinHeight),
      child: Padding(
        padding: effectivePadding,
        child: Row(
          children: [
            if (leading != null) ...[
              inSection ? _sectionDefaults(m, leading!) : leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  McSeparatorAnchor(
                    child: DefaultTextStyle.merge(
                      style: effectiveTitleStyle,
                      child: title,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    DefaultTextStyle.merge(
                      style: effectiveSubtitleStyle,
                      child: subtitle!,
                    ),
                  ],
                ],
              ),
            ),
            if (effectiveTrailing != null) ...[
              const SizedBox(width: 12),
              // A long value wraps instead of squeezing out the title.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.widthOf(context) * 0.5,
                ),
                child: inSection
                    ? _sectionDefaults(m, effectiveTrailing)
                    : effectiveTrailing,
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap == null && onLongPress == null) {
      return McSmoothCorners.clip(
        borderRadius: resolvedRadius,
        child: DecoratedBox(
          decoration: ShapeDecoration(color: backgroundColor, shape: shape),
          child: content,
        ),
      );
    }

    return _McListTilePressable(
      shape: shape,
      borderRadius: resolvedRadius,
      baseColor: backgroundColor,
      pressedColor: m.selectionFill,
      hoverColor: m.cardOverlay,
      enabled: enabled,
      onTap: onTap,
      onLongPress: onLongPress,
      child: content,
    );
  }

  /// Look of icons and plain text at either end of a row, unless they set
  /// their own.
  Widget _sectionDefaults(McTheme m, Widget child) => IconTheme.merge(
    data: const IconThemeData(size: 20),
    child: DefaultTextStyle.merge(
      style: TextStyle(
        fontSize: 17,
        color: enabled ? m.secondaryLabel : m.tertiaryLabel,
      ),
      child: child,
    ),
  );
}

class _McListTilePressable extends StatefulWidget {
  const _McListTilePressable({
    required this.shape,
    required this.borderRadius,
    required this.baseColor,
    required this.pressedColor,
    required this.hoverColor,
    required this.enabled,
    required this.onTap,
    required this.onLongPress,
    required this.child,
  });

  final ShapeBorder shape;
  final BorderRadius borderRadius;
  final Color baseColor;
  final Color pressedColor;
  final Color hoverColor;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  State<_McListTilePressable> createState() => _McListTilePressableState();
}

class _McListTilePressableState extends State<_McListTilePressable> {
  static const Duration _releaseFadeDuration = Duration(milliseconds: 150);

  bool _pressed = false;
  bool _hovered = false;

  bool get _interactive =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  void _handleLongPress() {
    if (!_interactive || widget.onLongPress == null) return;
    _setPressed(false);
    McHaptics.light();
    widget.onLongPress!();
  }

  @override
  void didUpdateWidget(covariant _McListTilePressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive && _pressed) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = McMotion.reduceMotionOf(context);
    final Color effectiveColor;
    if (_pressed && _interactive) {
      effectiveColor = widget.pressedColor;
    } else if (_hovered && _interactive && widget.baseColor.a == 0) {
      effectiveColor = widget.hoverColor;
    } else {
      effectiveColor = widget.baseColor;
    }

    // Respond on pointer-down with zero latency; fade out smoothly on release.
    final duration = (_pressed || reduced)
        ? Duration.zero
        : _releaseFadeDuration;

    return FocusableActionDetector(
      enabled: _interactive,
      mouseCursor: _interactive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (value) {
        if (_hovered != value) setState(() => _hovered = value);
      },
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            if (_interactive) widget.onTap?.call();
            return null;
          },
        ),
      },
      child: Semantics(
        button: _interactive,
        enabled: widget.enabled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _interactive ? (_) => _setPressed(true) : null,
          onTapUp: _interactive ? (_) => _setPressed(false) : null,
          onTapCancel: _interactive ? () => _setPressed(false) : null,
          onTap: _interactive ? widget.onTap : null,
          onLongPress: _interactive && widget.onLongPress != null
              ? _handleLongPress
              : null,
          child: McSmoothCorners.clip(
            borderRadius: widget.borderRadius,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOut,
              decoration: ShapeDecoration(
                color: effectiveColor,
                shape: widget.shape,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;

import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';
import '../theme/mc_text_styles.dart';
import 'mc_form_section.dart';
import 'mc_section_rows.dart';

// =============================================================================
// McField — Apple HIG / CupertinoUI text & password form field
// =============================================================================

/// Visual presentation style for [McField].
enum McFieldStyle {
  /// Standalone rounded-rect Cupertino input field with subtle fill and
  /// focus/error border transition. Default when used outside [McFormSection].
  filled,

  /// Borderless Apple HIG form-row style (`CupertinoTextFormFieldRow`),
  /// designed to sit inside an inset-grouped [McFormSection] separated by
  /// 0.5pt hairline dividers. Default when used inside [McFormSection].
  grouped,
}

enum _McFieldVariant { text, password }

/// A unified Cupertino HIG form-field widget covering text and password input.
///
/// When placed inside [McFormSection], [McField] automatically renders in the
/// borderless Apple HIG grouped form-row style ([McFieldStyle.grouped]) with
/// an inline [label], 44pt minimum touch height, iOS editing clear button, and
/// inline validation error reveal. When used standalone (e.g. inside a dialog),
/// it renders in the rounded [McFieldStyle.filled] style.
///
/// ```dart
/// McFormSection(
///   header: const Text('账号信息'),
///   labelWidth: 76,
///   children: [
///     McField.text(label: '用户名', placeholder: '必填', validator: ...),
///     McField.password(label: '密码', placeholder: '请输入密码', validator: ...),
///   ],
/// )
/// ```
class McField extends StatefulWidget {
  final _McFieldVariant _variant;

  // Shared
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? placeholder;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;
  final bool autofocus;
  final bool enabled;
  final bool readOnly;
  final TextAlign textAlign;
  final OverlayVisibilityMode? clearButtonMode;
  final McFieldStyle? style;
  final double? labelWidth;
  final Iterable<String>? autofillHints;
  final int? maxLength;
  final bool autocorrect;
  final bool enableSuggestions;

  // Password-only
  final String? showPasswordTooltip;
  final String? hidePasswordTooltip;

  // Text-only
  final TextInputType? keyboardType;
  final int? minLines;
  final int maxLines;
  final Widget? suffix;
  final bool obscureText;

  /// Text input field with Cupertino HIG styling and form validation.
  const McField.text({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.helper,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.onChanged,
    this.minLines,
    this.maxLines = 1,
    this.validator,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.maxLength,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.textAlign = TextAlign.start,
    this.clearButtonMode,
    this.style,
    this.labelWidth,
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
  }) : _variant = _McFieldVariant.text,
       showPasswordTooltip = null,
       hidePasswordTooltip = null;

  /// Password field with built-in visibility toggle and Cupertino HIG styling.
  const McField.password({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.helper,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
    this.onChanged,
    this.prefix,
    this.maxLength,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.textAlign = TextAlign.start,
    this.clearButtonMode,
    this.style,
    this.labelWidth,
    this.autofillHints,
    this.autocorrect = false,
    this.enableSuggestions = false,
    this.showPasswordTooltip,
    this.hidePasswordTooltip,
  }) : _variant = _McFieldVariant.password,
       keyboardType = null,
       minLines = null,
       maxLines = 1,
       suffix = null,
       obscureText = true;

  @override
  State<McField> createState() => _McFieldState();
}

class _McFieldState extends State<McField> {
  late TextEditingController _controller;
  late bool _ownsController;
  late FocusNode _focusNode;
  late bool _ownsFocusNode;
  bool _obscured = true;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _focused = _focusNode.hasFocus;
    _focusNode.addListener(_handleFocusChange);
    _obscured = widget._variant == _McFieldVariant.password;
  }

  @override
  void didUpdateWidget(covariant McField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (_ownsController) _controller.dispose();
      _ownsController = widget.controller == null;
      _controller = widget.controller ?? TextEditingController();
    }
    if (widget.focusNode != oldWidget.focusNode) {
      _focusNode.removeListener(_handleFocusChange);
      if (_ownsFocusNode) _focusNode.dispose();
      _ownsFocusNode = widget.focusNode == null;
      _focusNode = widget.focusNode ?? FocusNode();
      _focused = _focusNode.hasFocus;
      _focusNode.addListener(_handleFocusChange);
    }
  }

  void _handleFocusChange() {
    if (!mounted) return;
    final next = _focusNode.hasFocus;
    if (_focused != next) {
      setState(() => _focused = next);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsFocusNode) _focusNode.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final reduced = McMotion.reduceMotionOf(context);
    final isPassword = widget._variant == _McFieldVariant.password;
    final section = McFormSection.maybeOf(context);
    final effectiveStyle =
        widget.style ??
        (section != null ? McFieldStyle.grouped : McFieldStyle.filled);
    final effectiveLabelWidth = widget.labelWidth ?? section?.labelWidth;
    final effectiveClearButtonMode = !widget.enabled || widget.readOnly
        ? OverlayVisibilityMode.never
        : (widget.clearButtonMode ??
              (widget.maxLines == 1 && !isPassword
                  ? OverlayVisibilityMode.editing
                  : OverlayVisibilityMode.never));

    return FormField<String>(
      initialValue: _controller.text,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        Widget? suffixWidget = widget.suffix;
        if (isPassword) {
          final button = CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: const Size(28, 28),
            onPressed: widget.enabled
                ? () => setState(() => _obscured = !_obscured)
                : null,
            child: Icon(
              _obscured ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
              size: 18,
              color: widget.enabled ? m.secondaryLabel : m.tertiaryLabel,
            ),
          );
          final tooltipMessage = _obscured
              ? widget.showPasswordTooltip
              : widget.hidePasswordTooltip;
          suffixWidget = tooltipMessage == null
              ? button
              : Tooltip(message: tooltipMessage, child: button);
        }

        final textStyle = McTextStyles.callout(context)
            .copyWith(color: widget.enabled ? m.foreground : m.tertiaryLabel);
        final placeholderStyle = McTextStyles.callout(context)
            .copyWith(color: m.tertiaryLabel);

        final iconColor = field.hasError
            ? m.destructive
            : _focused
            ? m.primary
            : widget.enabled
            ? m.secondaryLabel
            : m.tertiaryLabel;

        if (effectiveStyle == McFieldStyle.grouped) {
          return _buildGroupedRow(
            context: context,
            field: field,
            m: m,
            reduced: reduced,
            isPassword: isPassword,
            // Same size as list rows in a section.
            textStyle: textStyle.copyWith(fontSize: 17),
            placeholderStyle: placeholderStyle.copyWith(fontSize: 17),
            iconColor: iconColor,
            suffixWidget: suffixWidget,
            clearButtonMode: effectiveClearButtonMode,
            labelWidth: effectiveLabelWidth,
          );
        }

        return _buildFilledField(
          context: context,
          field: field,
          m: m,
          reduced: reduced,
          isPassword: isPassword,
          textStyle: textStyle,
          placeholderStyle: placeholderStyle,
          iconColor: iconColor,
          suffixWidget: suffixWidget,
          clearButtonMode: effectiveClearButtonMode,
        );
      },
    );
  }

  Widget _buildGroupedRow({
    required BuildContext context,
    required FormFieldState<String> field,
    required McTheme m,
    required bool reduced,
    required bool isPassword,
    required TextStyle textStyle,
    required TextStyle placeholderStyle,
    required Color iconColor,
    required Widget? suffixWidget,
    required OverlayVisibilityMode clearButtonMode,
    required double? labelWidth,
  }) {
    final isMultiline = widget.maxLines > 1;
    final hasLeading = widget.label != null || widget.prefix != null;

    Widget? leadingWidget;
    if (hasLeading) {
      final labelStyle = McTextStyles.callout(context).copyWith(
        fontSize: 17,
        color: widget.enabled ? m.foreground : m.tertiaryLabel,
      );

      final Widget inner;
      if (widget.prefix != null && widget.label != null) {
        inner = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAnimatedPrefixIcon(iconColor, reduced),
            const SizedBox(width: McSpacing.xs),
            Flexible(
              child: McSeparatorAnchor(
                child: Text(
                  widget.label!,
                  style: labelStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        );
      } else if (widget.label != null) {
        inner = Text(
          widget.label!,
          style: labelStyle,
          overflow: TextOverflow.ellipsis,
        );
      } else {
        inner = _buildAnimatedPrefixIcon(iconColor, reduced);
      }

      leadingWidget = labelWidth != null
          ? SizedBox(width: labelWidth, child: inner)
          : inner;

      if (isMultiline) {
        leadingWidget = Padding(
          padding: const EdgeInsets.only(top: 1),
          child: leadingWidget,
        );
      }
    }

    final textField = CupertinoTextField(
      controller: _controller,
      focusNode: _focusNode,
      placeholder: widget.placeholder,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      textAlign: widget.textAlign,
      autofillHints: widget.autofillHints,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      obscureText: isPassword ? _obscured : widget.obscureText,
      clearButtonMode: clearButtonMode,
      cursorColor: m.primary,
      inputFormatters: widget.maxLength == null
          ? null
          : [LengthLimitingTextInputFormatter(widget.maxLength)],
      onChanged: (v) {
        field.didChange(v);
        widget.onChanged?.call(v);
      },
      onSubmitted: widget.onFieldSubmitted,
      suffix: suffixWidget == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: McSpacing.xs),
              child: suffixWidget,
            ),
      padding: EdgeInsets.zero,
      // Use an empty BoxDecoration instead of null: CupertinoTextField paints
      // its own unrounded disabledColor rectangle whenever decoration == null
      // and enabled == false.
      decoration: const BoxDecoration(),
      style: textStyle,
      placeholderStyle: placeholderStyle,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              crossAxisAlignment: isMultiline
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                if (leadingWidget != null) ...[
                  leadingWidget,
                  const SizedBox(width: McSpacing.sm),
                ],
                Expanded(
                  child: widget.label == null
                      ? McSeparatorAnchor(child: textField)
                      : textField,
                ),
              ],
            ),
            if (!field.hasError && widget.helper != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  widget.helper!,
                  style: McTextStyles.footnote(context),
                ),
              ),
            _buildErrorReveal(
              context: context,
              field: field,
              m: m,
              reduced: reduced,
              padding: const EdgeInsets.only(top: 6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilledField({
    required BuildContext context,
    required FormFieldState<String> field,
    required McTheme m,
    required bool reduced,
    required bool isPassword,
    required TextStyle textStyle,
    required TextStyle placeholderStyle,
    required Color iconColor,
    required Widget? suffixWidget,
    required OverlayVisibilityMode clearButtonMode,
  }) {
    final borderColor = field.hasError
        ? m.destructive
        : _focused
        ? m.primary
        : m.separator.withValues(alpha: 0.25);
    final borderWidth = field.hasError
        ? 1.0
        : _focused
        ? 1.5
        : 0.5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
            child: Text(
              widget.label!,
              style: McTextStyles.footnote(context)
                  .copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: borderColor),
          duration: reduced ? Duration.zero : const Duration(milliseconds: 130),
          curve: McMotion.curveM,
          builder: (context, color, child) => DecoratedBox(
            decoration: ShapeDecoration(
              color: McGlass.isInside(context)
                  ? McGlass.controlFillOf(context)
                  : m.input,
              shape: McSmoothCorners.shape(
                BorderRadius.circular(McRadii.navigation),
                side: BorderSide(
                  color: color ?? borderColor,
                  width: borderWidth,
                ),
              ),
            ),
            child: child,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Center(
              heightFactor: 1.0,
              child: CupertinoTextField(
                controller: _controller,
                focusNode: _focusNode,
                placeholder: widget.placeholder,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                minLines: widget.minLines,
                maxLines: widget.maxLines,
                autofocus: widget.autofocus,
                enabled: widget.enabled,
                readOnly: widget.readOnly,
                textAlign: widget.textAlign,
                autofillHints: widget.autofillHints,
                autocorrect: widget.autocorrect,
                enableSuggestions: widget.enableSuggestions,
                obscureText: isPassword ? _obscured : widget.obscureText,
                clearButtonMode: clearButtonMode,
                cursorColor: m.primary,
                inputFormatters: widget.maxLength == null
                    ? null
                    : [LengthLimitingTextInputFormatter(widget.maxLength)],
                onChanged: (v) {
                  field.didChange(v);
                  widget.onChanged?.call(v);
                },
                onSubmitted: widget.onFieldSubmitted,
                prefix: widget.prefix == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(left: 14),
                        child: _buildAnimatedPrefixIcon(iconColor, reduced),
                      ),
                suffix: suffixWidget == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: suffixWidget,
                      ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                // Empty BoxDecoration avoids CupertinoTextField's unrounded
                // disabledColor fill inside the outer rounded DecoratedBox.
                decoration: const BoxDecoration(),
                style: textStyle,
                placeholderStyle: placeholderStyle,
              ),
            ),
          ),
        ),
        if (!field.hasError && widget.helper != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
            child: Text(widget.helper!, style: McTextStyles.footnote(context)),
          ),
        _buildErrorReveal(
          context: context,
          field: field,
          m: m,
          reduced: reduced,
          padding: const EdgeInsets.only(left: 4, top: 6),
        ),
      ],
    );
  }

  Widget _buildAnimatedPrefixIcon(Color iconColor, bool reduced) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: iconColor),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 130),
      curve: McMotion.curveM,
      builder: (context, color, child) => IconTheme.merge(
        data: IconThemeData(size: 18, color: color ?? iconColor),
        child: child!,
      ),
      child: widget.prefix,
    );
  }

  Widget _buildErrorReveal({
    required BuildContext context,
    required FormFieldState<String> field,
    required McTheme m,
    required bool reduced,
    required EdgeInsets padding,
  }) {
    return AnimatedSize(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 150),
      curve: McMotion.curveE,
      alignment: Alignment.topLeft,
      child: !field.hasError
          ? const SizedBox(width: double.infinity)
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: reduced ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 150),
              curve: McMotion.curveE,
              builder: (context, t, child) => Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 6 * (1 - t)),
                  child: child,
                ),
              ),
              child: Padding(
                padding: padding,
                child: Text(
                  field.errorText ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: m.destructive,
                  ),
                ),
              ),
            ),
    );
  }
}

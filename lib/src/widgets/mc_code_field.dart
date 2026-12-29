import 'dart:ui' show FontFeature, ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../utils/cupertino_strings.dart';

enum McCodeStatus { idle, verifying, error, success }

/// One editable input, six visual cells and one continuously moving focus ring.
///
/// Submission stays with the caller. [onCompleted] fires once per changed full
/// value; selection changes and rebuilds never resubmit it. Async callers must
/// associate [status] with [statusCode] so late results cannot style new input.
class McCodeField extends StatefulWidget {
  const McCodeField({
    super.key,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.validator,
    this.onChanged,
    this.onCompleted,
    this.onFieldSubmitted,
    this.semanticLabel,
    this.status = McCodeStatus.idle,
    this.statusCode,
    this.footer,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onFieldSubmitted;
  final String? semanticLabel;
  final McCodeStatus status;
  final String? statusCode;

  /// Optional resend action, placed below the cells to preserve their geometry.
  final Widget? footer;

  @override
  State<McCodeField> createState() => _McCodeFieldState();
}

class _McCodeFieldState extends State<McCodeField>
    with SingleTickerProviderStateMixin {
  final _menu = ContextMenuController();
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  late TextEditingController _text;
  late FocusNode _focus;
  late final AnimationController _position;
  late String _previous;
  double _step = 0;
  double _separator = 0;
  double? _target;

  McCodeStatus get _status =>
      widget.statusCode == _text.text ? widget.status : McCodeStatus.idle;

  int get _index {
    final selection = _text.selection;
    return (selection.isValid ? selection.start : _text.text.length).clamp(
      0,
      5,
    );
  }

  double get _destination => _index * _step + (_index >= 3 ? _separator : 0);

  @override
  void initState() {
    super.initState();
    _position = AnimationController.unbounded(vsync: this);
    _attach();
  }

  void _attach() {
    _text = widget.controller ?? TextEditingController();
    _focus = widget.focusNode ?? FocusNode();
    _previous = _text.text;
    _text.addListener(_changed);
    _focus.addListener(_focusChanged);
  }

  void _detach(McCodeField owner) {
    _text.removeListener(_changed);
    _focus.removeListener(_focusChanged);
    if (owner.controller == null) _text.dispose();
    if (owner.focusNode == null) _focus.dispose();
  }

  @override
  void didUpdateWidget(covariant McCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.focusNode != widget.focusNode) {
      // Keep owned input/focus when only the other dependency changes.
      final oldText = _text;
      final oldFocus = _focus;
      oldText.removeListener(_changed);
      oldFocus.removeListener(_focusChanged);
      if (oldWidget.controller != widget.controller) {
        _text = widget.controller ?? TextEditingController(text: oldText.text);
        if (oldWidget.controller == null) oldText.dispose();
      }
      if (oldWidget.focusNode != widget.focusNode) {
        _focus = widget.focusNode ?? FocusNode();
        if (oldWidget.focusNode == null) oldFocus.dispose();
      }
      _previous = _text.text;
      _text.addListener(_changed);
      _focus.addListener(_focusChanged);
    }
  }

  void _focusChanged() {
    if (!_focus.hasFocus) _menu.remove();
    setState(() {});
  }

  void _showPaste(Offset anchor) {
    _focus.requestFocus();
    _menu.show(
      context: context,
      contextMenuBuilder: (context) => withCupertinoStrings(
        context,
        CupertinoAdaptiveTextSelectionToolbar.buttonItems(
          anchors: TextSelectionToolbarAnchors(primaryAnchor: anchor),
          buttonItems: [
            ContextMenuButtonItem(
              type: ContextMenuButtonType.paste,
              onPressed: () async {
                _menu.remove();
                final data = await Clipboard.getData(Clipboard.kTextPlain);
                if (!mounted ||
                    !widget.enabled ||
                    _status == McCodeStatus.verifying ||
                    _status == McCodeStatus.success) {
                  return;
                }
                final digits = (data?.text ?? '').replaceAll(
                  RegExp(r'[^0-9]'),
                  '',
                );
                if (digits.isEmpty) return;
                final code = digits.substring(0, digits.length.clamp(0, 6));
                _text.value = TextEditingValue(
                  text: code,
                  selection: TextSelection.collapsed(offset: code.length),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _changed() {
    final value = _text.text;
    final changed = value != _previous;
    _previous = value;
    if (changed) _fieldKey.currentState?.didChange(value);
    setState(() {});
    if (changed) {
      widget.onChanged?.call(value);
      if (RegExp(r'^\d{6}$').hasMatch(value)) widget.onCompleted?.call(value);
    }
  }

  @override
  void dispose() {
    _menu.remove();
    _detach(widget);
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final reduced = McMotion.reduceMotionOf(context);
    final locked =
        !widget.enabled ||
        _status == McCodeStatus.verifying ||
        _status == McCodeStatus.success;
    return FormField<String>(
      key: _fieldKey,
      initialValue: _text.text,
      validator: (_) => widget.validator?.call(_text.text),
      builder: (field) {
        final error = field.hasError || _status == McCodeStatus.error;
        final color = error
            ? m.destructive
            : _status == McCodeStatus.success
            ? m.success
            : m.foreground;
        final fill = error
            ? m.dangerSoft
            : _status == McCodeStatus.success
            ? m.successSoft
            : m.brightness == Brightness.dark
            ? m.surfaceMuted
            : Color.alphaBlend(
                m.foreground.withValues(alpha: .035),
                m.background,
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                // 360 px at rest; shrink cells on narrow layouts. Grow vertically
                // for accessibility text sizes instead of clipping the glyphs.
                final width = constraints.maxWidth.isFinite
                    ? (constraints.maxWidth - 12).clamp(0.0, 420.0)
                    : 360.0;
                final gap = width * .024;
                _separator = width * .06;
                final cellWidth = (width - gap * 5 - _separator) / 6;
                final height =
                    (cellWidth * 1.28).clamp(52.0, 88.0) +
                    (MediaQuery.textScalerOf(context).scale(28) - 28).clamp(
                      0,
                      100,
                    );
                _step = cellWidth + gap;
                final destination = _destination;
                if (_target != destination || reduced) {
                  final initial = _target == null;
                  _target = destination;
                  McMotion.springTo(
                    _position,
                    destination,
                    spring: McMotion.springA,
                    reduceMotion: reduced || initial,
                  );
                }
                final radius = BorderRadius.circular(cellWidth * .28);
                return Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: width,
                    height: height + 12,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Invisible paint only: retains native editing, autofill,
                        // keyboard and accessibility semantics as a single field.
                        Positioned.fill(
                          child: Opacity(
                            opacity: 0,
                            alwaysIncludeSemantics: true,
                            child: CupertinoTextField(
                              controller: _text,
                              focusNode: _focus,
                              autofocus: widget.autofocus,
                              enabled: widget.enabled,
                              readOnly: locked,
                              textDirection: TextDirection.ltr,
                              showCursor: false,
                              cursorOpacityAnimates: false,
                              placeholder: widget.semanticLabel,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.oneTimeCode],
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              onSubmitted: locked
                                  ? null
                                  : widget.onFieldSubmitted,
                            ),
                          ),
                        ),
                        ExcludeSemantics(
                          child: Stack(
                            children: [
                              for (var i = 0; i < 6; i++)
                                Positioned(
                                  left: i * _step + (i >= 3 ? _separator : 0),
                                  top: 6,
                                  width: cellWidth,
                                  height: height,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onLongPressStart: locked
                                        ? null
                                        : (details) => _showPaste(
                                            details.globalPosition,
                                          ),
                                    onTap: locked
                                        ? null
                                        : () {
                                            _focus.requestFocus();
                                            final start = i.clamp(
                                              0,
                                              _text.text.length,
                                            );
                                            _text.selection = TextSelection(
                                              baseOffset: start,
                                              extentOffset: (start + 1).clamp(
                                                0,
                                                _text.text.length,
                                              ),
                                            );
                                          },
                                    child: AnimatedContainer(
                                      duration: reduced
                                          ? Duration.zero
                                          : Duration(
                                              milliseconds:
                                                  _status ==
                                                      McCodeStatus.success
                                                  ? 160
                                                  : 130,
                                            ),
                                      curve: McMotion.curveM,
                                      decoration: BoxDecoration(
                                        color: fill,
                                        borderRadius: radius,
                                      ),
                                      alignment: Alignment.center,
                                      child: _CodeDigit(
                                        digit: i < _text.text.length
                                            ? _text.text[i]
                                            : '',
                                        color: color,
                                        colorDuration: Duration(
                                          milliseconds:
                                              _status == McCodeStatus.success
                                              ? 160
                                              : 130,
                                        ),
                                        reduced: reduced,
                                      ),
                                    ),
                                  ),
                                ),
                              Positioned(
                                left: 3 * _step - gap,
                                width: _separator + gap,
                                top: 6,
                                height: height,
                                child: Center(
                                  child: Text(
                                    '−',
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: m.tertiaryLabel,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: AnimatedOpacity(
                              opacity: _focus.hasFocus && !locked ? 1 : 0,
                              duration: reduced
                                  ? Duration.zero
                                  : const Duration(milliseconds: 80),
                              curve: McMotion.curveX,
                              child: AnimatedBuilder(
                                animation: _position,
                                builder: (context, _) => Stack(
                                  children: [
                                    Positioned(
                                      left: _position.value - 4,
                                      top: 2,
                                      width: cellWidth + 8,
                                      height: height + 8,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            cellWidth * .28 + 4,
                                          ),
                                          border: Border.all(
                                            color: color.withValues(
                                              alpha: .045,
                                            ),
                                            width: 4,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: _position.value,
                                      top: 6,
                                      width: cellWidth,
                                      height: height,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius: radius,
                                          border: Border.all(
                                            color: color,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (field.hasError)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    field.errorText!,
                    style: TextStyle(color: m.destructive, fontSize: 13),
                  ),
                ),
              ),
            if (widget.footer != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: widget.footer!,
              ),
          ],
        );
      },
    );
  }
}

class _CodeDigit extends StatelessWidget {
  const _CodeDigit({
    required this.digit,
    required this.color,
    required this.reduced,
    required this.colorDuration,
  });
  final String digit;
  final Color color;
  final bool reduced;
  final Duration colorDuration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: reduced ? Duration.zero : colorDuration,
    curve: McMotion.curveM,
    builder: (context, value, _) => _digit(value ?? color),
  );

  Widget _digit(Color animatedColor) {
    final text = Text(
      digit,
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w400,
        color: animatedColor,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    if (reduced) return text;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 110),
      reverseDuration: Duration.zero,
      switchInCurve: McMotion.curveE,
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = animation.value.clamp(0.0, 1.0);
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 4 * (1 - t)),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: 3 * (1 - t),
                  sigmaY: 3 * (1 - t),
                ),
                child: child,
              ),
            ),
          );
        },
      ),
      child: KeyedSubtree(key: ValueKey(digit), child: text),
    );
  }
}

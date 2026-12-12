import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'mc_motion.dart';

/// Text whose changed characters roll one line up or down (E 130 ms) while the
/// unchanged characters stay still.
///
/// Numeric values roll in the direction of the change (increase → up). When the
/// text is at rest it is a single [Text], so semantics and finders behave
/// normally. Honors the platform's reduce-motion setting.
class McRollingText extends StatefulWidget {
  const McRollingText(
    this.text, {
    super.key,
    this.style,
    this.duration = const Duration(milliseconds: 130),
  });

  final String text;
  final TextStyle? style;
  final Duration duration;

  @override
  State<McRollingText> createState() => _McRollingTextState();
}

class _McRollingTextState extends State<McRollingText> {
  Timer? _settle;
  String _previous = '';
  double _direction = 1;
  bool _rolling = false;

  @override
  void didUpdateWidget(McRollingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text || McMotion.reduceMotionOf(context)) {
      return;
    }
    final from = num.tryParse(oldWidget.text.replaceAll(',', ''));
    final to = num.tryParse(widget.text.replaceAll(',', ''));
    _direction = from != null && to != null && to < from ? -1 : 1;
    _previous = oldWidget.text;
    _rolling = true;
    _settle?.cancel();
    _settle = Timer(widget.duration + const Duration(milliseconds: 30), () {
      if (mounted) setState(() => _rolling = false);
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_rolling) return Text(widget.text, style: widget.style);

    // Align by the trailing character so units and ones digits stay put.
    final now = widget.text.characters.toList();
    final before = _previous.characters.toList();
    final length = now.length;
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: DefaultTextStyle.merge(
        style: widget.style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < length; i++)
              _Glyph(
                char: now[i],
                from: (before.length - length + i) < 0
                    ? ' '
                    : (before[before.length - length + i] != now[i]
                          ? before[before.length - length + i]
                          : null),
                direction: _direction,
                duration: widget.duration,
              ),
          ],
        ),
      ),
    );
  }
}

class _Glyph extends StatefulWidget {
  const _Glyph({
    required this.char,
    required this.from,
    required this.direction,
    required this.duration,
  });

  final String char;

  /// The character shown before the change, or null when [char] is unchanged.
  final String? from;
  final double direction;
  final Duration duration;

  @override
  State<_Glyph> createState() => _GlyphState();
}

class _GlyphState extends State<_Glyph> {
  late String _shown = widget.from ?? widget.char;

  @override
  void initState() {
    super.initState();
    if (_shown != widget.char) {
      // Mount with the old glyph, then switch so AnimatedSwitcher rolls it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _shown = widget.char);
      });
    }
  }

  @override
  void didUpdateWidget(covariant _Glyph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.char != widget.char) _shown = widget.char;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.from == null) return Text(widget.char);
    final key = ValueKey<String>(_shown);
    return ClipRect(
      child: AnimatedSwitcher(
        duration: widget.duration,
        switchInCurve: McMotion.curveE,
        switchOutCurve: McMotion.curveE,
        transitionBuilder: (child, animation) {
          final entering = child.key == key;
          final offset = Tween<Offset>(
            begin: Offset(
              0,
              (entering ? widget.direction : -widget.direction) * 0.8,
            ),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: Text(_shown, key: key),
      ),
    );
  }
}

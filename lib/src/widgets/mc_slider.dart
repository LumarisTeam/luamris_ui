import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';

/// Continuous or stepped slider: a Liquid Glass slider where supported,
/// otherwise a Material [Slider] with the same parameters.
class McSlider extends StatelessWidget {
  const McSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.activeColor,
  });

  static const double _thumbRadius = 15;

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    if (!McGlassTheme.isLiquid(context)) {
      return Slider(
        value: value,
        onChanged: onChanged,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        min: min,
        max: max,
        divisions: divisions,
        activeColor: activeColor,
        // The Material default is the card color, invisible on a card.
        inactiveColor: McGlass.trackFillOf(context),
      );
    }
    final m = context.mc;
    final slider = GlassTheme(
      data: GlassThemeData.ios27(brightness: m.brightness),
      child: GlassSlider(
        value: value,
        onChanged: onChanged,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        min: min,
        max: max,
        divisions: divisions,
        thumbRadius: _thumbRadius,
        activeColor: activeColor ?? m.primary,
        inactiveColor: McGlass.trackFillOf(context),
        quality: GlassQuality.premium,
      ),
    );
    if (onChanged == null) return slider;
    // GlassSlider only follows drags; a tap on the track moves the thumb there,
    // as with [Slider].
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        excludeFromSemantics: true,
        onTapUp: (details) {
          final next = _valueAt(
            details.localPosition.dx,
            constraints.maxWidth,
            Directionality.of(context),
          );
          if (next == value) return;
          onChangeStart?.call(value);
          onChanged(next);
          onChangeEnd?.call(next);
        },
        child: slider,
      ),
    );
  }

  double _valueAt(double dx, double width, TextDirection direction) {
    var t = ((dx - _thumbRadius) / (width - _thumbRadius * 2)).clamp(0.0, 1.0);
    if (direction == TextDirection.rtl) t = 1 - t;
    final divisions = this.divisions;
    if (divisions != null) t = (t * divisions).round() / divisions;
    return min + t * (max - min);
  }
}

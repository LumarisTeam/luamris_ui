import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/mc_haptics.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';

/// A themed iOS sliding segmented control backed by
/// [CupertinoSlidingSegmentedControl] (critically damped spring
/// `k = 503.551, c = 44.88`, 9pt outer radius, 7pt thumb radius, 28pt min
/// height) with automatic haptic selection feedback.
///
/// With Liquid Glass it becomes a capsule whose thumb is a jelly lens. [padding],
/// [thumbColor] and [proportionalWidth] only apply to the Cupertino version.
/// That version is also used for children without a plain text label, and for
/// large accessibility text, which the capsule cannot fit.
class McSegmentedControl<T extends Object> extends StatelessWidget {
  const McSegmentedControl({
    super.key,
    required this.children,
    required this.groupValue,
    required this.onValueChanged,
    this.padding = const EdgeInsets.symmetric(vertical: 2, horizontal: 3),
    this.backgroundColor,
    this.thumbColor,
    this.proportionalWidth = false,
    this.enableHaptics = true,
  });

  final Map<T, Widget> children;
  final T? groupValue;
  final ValueChanged<T?> onValueChanged;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? thumbColor;
  final bool proportionalWidth;
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final keys = children.keys.toList();
    final selectedIndex = groupValue == null ? -1 : keys.indexOf(groupValue!);
    if (selectedIndex >= 0 &&
        keys.length >= 2 &&
        McGlassTheme.isLiquid(context) &&
        MediaQuery.textScalerOf(context).scale(_fontSize) <= _maxLiquidText) {
      final labels = [for (final key in keys) ?_labelOf(children[key]!)];
      if (labels.length == keys.length) {
        return _buildLiquid(context, keys, labels, selectedIndex);
      }
    }
    final styledChildren = <T, Widget>{
      for (final entry in children.entries)
        entry.key: DefaultTextStyle.merge(
          style: TextStyle(
            fontSize: 13,
            fontWeight: entry.key == groupValue
                ? FontWeight.w600
                : FontWeight.w500,
            color: entry.key == groupValue ? m.foreground : m.secondaryLabel,
          ),
          child: entry.value,
        ),
    };

    return CupertinoSlidingSegmentedControl<T>(
      children: styledChildren,
      groupValue: groupValue,
      padding: padding,
      proportionalWidth: proportionalWidth,
      backgroundColor: backgroundColor ?? m.secondary,
      thumbColor:
          thumbColor ??
          (m.background.computeLuminance() > 0.5 ? m.card : m.surfaceSunken),
      onValueChanged: (value) {
        if (enableHaptics && value != groupValue) {
          McHaptics.selection();
        }
        onValueChanged(value);
      },
    );
  }

  static const double _fontSize = 13;
  static const double _maxLiquidText = 20;

  /// The text inside [child], looking through simple layout wrappers.
  static String? _labelOf(Widget? child) => switch (child) {
    Text(:final data) => data,
    Padding(:final child) => _labelOf(child),
    Align(:final child) => _labelOf(child),
    SizedBox(:final child) => _labelOf(child),
    _ => null,
  };

  /// Width that fits every label, for parents that do not limit it.
  double _naturalWidth(BuildContext context, List<String> labels) {
    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: DefaultTextStyle.of(context).style.merge(
            const TextStyle(fontSize: _fontSize, fontWeight: FontWeight.w600),
          ),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return (widest + 28) * labels.length;
  }

  Widget _buildLiquid(
    BuildContext context,
    List<T> keys,
    List<String> labels,
    int selectedIndex,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final control = _buildGlassControl(
          context,
          keys,
          labels,
          selectedIndex,
        );
        if (constraints.hasBoundedWidth) return control;
        return SizedBox(
          width: math.max(constraints.minWidth, _naturalWidth(context, labels)),
          child: control,
        );
      },
    );
  }

  Widget _buildGlassControl(
    BuildContext context,
    List<T> keys,
    List<String> labels,
    int selectedIndex,
  ) {
    final m = context.mc;
    return GlassTheme(
      data: GlassThemeData.ios27(brightness: m.brightness),
      child: GlassSegmentedControl(
        height: math.max(
          36,
          MediaQuery.textScalerOf(context).scale(_fontSize) * 1.35 + 12,
        ),
        quality: GlassQuality.premium,
        backgroundColor: backgroundColor ?? McGlass.trackFillOf(context),
        // The package default for dark is a blue-leaning system grey.
        indicatorColor: m.brightness == Brightness.dark
            ? const Color(0x4DEBEBEB)
            : null,
        selectedTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: m.foreground,
        ),
        unselectedTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: m.foreground.withValues(alpha: 0.72),
        ),
        segments: [for (final label in labels) GlassSegment(label: label)],
        selectedIndex: selectedIndex,
        onSegmentSelected: (index) {
          if (enableHaptics && index != selectedIndex) McHaptics.selection();
          onValueChanged(keys[index]);
        },
      ),
    );
  }
}

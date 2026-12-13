import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_haptics.dart';
import '../theme/mc_context.dart';

/// A themed iOS sliding segmented control backed by
/// [CupertinoSlidingSegmentedControl] (critically damped spring
/// `k = 503.551, c = 44.88`, 9pt outer radius, 7pt thumb radius, 28pt min
/// height) with automatic haptic selection feedback.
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
      thumbColor: thumbColor ??
          (m.background.computeLuminance() > 0.5 ? m.card : m.surfaceSunken),
      onValueChanged: (value) {
        if (enableHaptics && value != groupValue) {
          McHaptics.selection();
        }
        onValueChanged(value);
      },
    );
  }
}

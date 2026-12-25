import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../motion/mc_haptics.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';

/// On/off switch: a Liquid Glass switch where supported, otherwise a
/// [CupertinoSwitch].
class McSwitch extends StatefulWidget {
  const McSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
  });

  final bool value;

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Track color while on. Defaults to the system green.
  final Color? activeColor;

  @override
  State<McSwitch> createState() => _McSwitchState();
}

class _McSwitchState extends State<McSwitch> {
  static const Duration _settle = Duration(milliseconds: 450);

  Timer? _revert;

  @override
  void dispose() {
    _revert?.cancel();
    super.dispose();
  }

  /// A dragged [GlassSwitch] stays where it was dropped until it is rebuilt.
  /// If the host rejects the change, rebuild it so the thumb goes back.
  void _handleChanged(bool value) {
    widget.onChanged!(value);
    _revert?.cancel();
    _revert = Timer(_settle, () {
      if (mounted && widget.value != value) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final onChanged = widget.onChanged;
    final activeColor = widget.activeColor;
    if (!McGlassTheme.isLiquid(context)) {
      return CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: activeColor,
        inactiveTrackColor: McGlass.contentFillOf(context),
      );
    }
    final m = context.mc;
    return GlassTheme(
      data: GlassThemeData.ios27(brightness: m.brightness),
      child: GlassSwitch(
        value: value,
        onChanged: onChanged == null ? null : _handleChanged,
        activeColor: activeColor ?? m.success,
        // The package default is a blue-leaning system grey.
        inactiveColor: m.brightness == Brightness.dark
            ? const Color(0x4DEBEBEB)
            : const Color(0x4D3C3C3C),
        quality: GlassQuality.premium,
        enableHaptics: McHaptics.enabled,
      ),
    );
  }
}

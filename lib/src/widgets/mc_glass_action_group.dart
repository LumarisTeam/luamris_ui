import 'package:material_ui/material_ui.dart';

import '../motion/mc_jelly.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';

/// Header buttons that share one glass capsule, as in iOS 26 navigation bars.
///
/// A single [IconButton] becomes a circle. Without Liquid Glass this is a plain
/// [Row], so the buttons look as they do today.
class McGlassActionGroup extends StatelessWidget {
  const McGlassActionGroup({super.key, required this.children});

  static const double height = 44;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final row = Row(mainAxisSize: MainAxisSize.min, children: children);
    if (children.isEmpty || !McGlassTheme.isLiquid(context)) return row;

    final m = context.mc;
    return McJellyPress(
      child: McGlass(
        radius: height / 2,
        density: McGlassDensity.regular,
        color: m.brightness == Brightness.dark
            ? m.secondary
            : m.groupedBackground,
        child: SizedBox(
          height: height,
          child: IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(
                fixedSize: const Size.square(height),
                minimumSize: const Size.square(height),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                // Ink would be drawn below the glass.
                foregroundColor: m.foreground,
                iconSize: 22,
                overlayColor: Colors.transparent,
                splashFactory: NoSplash.splashFactory,
              ),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: m.foreground, size: 22),
              child: row,
            ),
          ),
        ),
      ),
    );
  }
}

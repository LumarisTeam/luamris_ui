import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_jelly.dart';
import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';

/// Role of a [McCapsuleButton].
enum McCapsuleRole { neutral, primary, destructive }

/// Capsule action on a Liquid Glass dialog or action sheet. Internal.
class McCapsuleButton extends StatelessWidget {
  const McCapsuleButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.role = McCapsuleRole.neutral,
    this.fontWeight = FontWeight.w600,
  });

  final VoidCallback onPressed;
  final Widget child;
  final McCapsuleRole role;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final isDark = m.brightness == Brightness.dark;
    final (Color fill, Color foreground) = switch (role) {
      McCapsuleRole.neutral => (McGlass.controlFillOf(context), m.foreground),
      McCapsuleRole.primary => (m.primary, m.primaryForeground),
      // The system red is too light for text on a tinted fill.
      McCapsuleRole.destructive => (
        m.destructive.withValues(alpha: isDark ? 0.26 : 0.16),
        isDark ? const Color(0xFFFF8A82) : const Color(0xFFC40012),
      ),
    };

    return McJellyPress(
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        pressedOpacity: 0.8,
        onPressed: onPressed,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: ShapeDecoration(
            color: fill,
            shape: const StadiumBorder(),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: foreground,
              fontSize: 17,
              height: 1.25,
              fontWeight: fontWeight,
              decoration: TextDecoration.none,
            ),
            textAlign: TextAlign.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

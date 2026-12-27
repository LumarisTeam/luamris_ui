import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_motion.dart';

/// A Cupertino page route that follows Apple HIG push/pop physics (500 ms
/// `fastEaseInToSlowEaseOut`, `-1/3` parallax, 20pt left-edge interactive back
/// gesture) and automatically degrades to a calm cross-fade when the platform
/// requests reduced motion.
class McPageRoute<T> extends CupertinoPageRoute<T> {
  McPageRoute({
    required super.builder,
    super.title,
    super.settings,
    super.requestFocus,
    super.maintainState = true,
    super.fullscreenDialog = false,
    super.allowSnapshotting = true,
    super.barrierDismissible = false,
  });

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (McMotion.reduceMotionOf(context)) {
      // Runs on every tick, so the curve follows the current direction.
      return FadeTransition(
        opacity: animation.drive(
          CurveTween(
            curve: animation.status == AnimationStatus.reverse
                ? Curves.easeIn
                : Curves.easeOut,
          ),
        ),
        child: child,
      );
    }
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

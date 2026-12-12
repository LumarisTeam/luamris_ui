import 'dart:async';
import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import 'mc_dialog.dart';

/// Toast and dialog feedback utilities.
///
/// Dialog capabilities live in `mc_dialog.dart` (`showMcDialog`,
/// `showMcConfirmDialog`, `showMcInputDialog`).
abstract final class McFeedback {
  /// Show an informational toast (alias for [showInfo]).
  static Future<void> showMessage(
    BuildContext context, {
    required String message,
    String title = '',
  }) {
    return showInfo(context, message: message, title: title);
  }

  /// Show an informational (blue) toast.
  static Future<void> showInfo(
    BuildContext context, {
    required String message,
    String? title,
  }) {
    return _showToast(
      context,
      message: message,
      title: title,
      icon: CupertinoIcons.info_circle_fill,
      tint: context.mc.primary,
    );
  }

  /// Show a success (green) toast.
  static Future<void> showSuccess(
    BuildContext context, {
    required String message,
    String? title,
  }) {
    return _showToast(
      context,
      message: message,
      title: title,
      icon: CupertinoIcons.check_mark_circled_solid,
      tint: context.mc.success,
    );
  }

  /// Show an error (red) toast.
  static Future<void> showError(
    BuildContext context, {
    required String message,
    String? title,
  }) {
    return _showToast(
      context,
      message: message,
      title: title,
      icon: CupertinoIcons.exclamationmark_triangle_fill,
      tint: context.mc.destructive,
    );
  }

  /// Show a confirmation dialog.
  ///
  /// Returns `true` if the user confirmed, `false` if cancelled, or `null` if
  /// dismissed.
  static Future<bool?> confirm(
    BuildContext context, {
    required String message,
    String title = '',
    String cancelText = '',
    String confirmText = '',
    bool destructive = false,
    bool barrierDismissible = false,
  }) {
    return showMcConfirmDialog(
      context: context,
      title: title.isEmpty ? null : title,
      message: message,
      cancelText: cancelText,
      confirmText: confirmText,
      destructive: destructive,
      barrierDismissible: barrierDismissible,
    );
  }

  static Future<void> _showToast(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color tint,
    String? title,
  }) async {
    final hasTitle = title != null && title.trim().isNotEmpty;
    final overlay = Overlay.of(context, rootOverlay: true);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    final done = Completer<void>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _McFeedbackToast(
        onDismissed: () {
          if (entry.mounted) entry.remove();
          if (!done.isCompleted) done.complete();
        },
        message: message,
        title: hasTitle ? title.trim() : null,
        icon: icon,
        tint: tint,
        bottomOffset: bottomInset + bottomPadding + 28,
      ),
    );

    overlay.insert(entry);
    await done.future;
  }
}

// ── private implementation widgets ──────────────────────────────────────

class _McFeedbackToast extends StatefulWidget {
  const _McFeedbackToast({
    required this.onDismissed,
    required this.message,
    required this.icon,
    required this.tint,
    required this.bottomOffset,
    this.title,
  });

  final String message;
  final String? title;
  final IconData icon;
  final Color tint;
  final double bottomOffset;
  final VoidCallback onDismissed;

  @override
  State<_McFeedbackToast> createState() => _McFeedbackToastState();
}

class _McFeedbackToastState extends State<_McFeedbackToast>
    with SingleTickerProviderStateMixin {
  static const _visible = Duration(seconds: 3);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    reverseDuration: const Duration(milliseconds: 110),
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduced = McMotion.reduceMotionOf(context);
    if (reduced) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    _timer = Timer(_visible, () {
      if (!mounted) return;
      if (reduced) {
        widget.onDismissed();
      } else {
        _controller.reverse().whenComplete(() {
          if (mounted) widget.onDismissed();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String get message => widget.message;
  String? get title => widget.title;
  IconData get icon => widget.icon;
  Color get tint => widget.tint;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final animation = CurvedAnimation(
      parent: _controller,
      curve: McMotion.curveE,
      reverseCurve: McMotion.curveX,
    );

    return Positioned(
      left: 20,
      right: 20,
      bottom: widget.bottomOffset,
      child: FadeTransition(
        opacity: animation,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, 6 * (1 - animation.value)),
            child: child,
          ),
          child: IgnorePointer(
            child: SafeArea(
              top: false,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(m.radiusLg),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xE61C1C1E),
                        borderRadius: BorderRadius.circular(m.radiusLg),
                        border: Border.all(color: const Color(0x1AFFFFFF)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(icon, color: tint, size: 20),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (title != null) ...[
                                    Text(
                                      title!,
                                      style: const TextStyle(
                                        color: Color(0xFFFFFFFF),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        height: 1.25,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                  ],
                                  Text(
                                    message,
                                    style: const TextStyle(
                                      color: Color(0xFFFFFFFF),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      height: 1.35,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

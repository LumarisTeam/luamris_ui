import 'dart:ui' show SemanticsRole;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../theme/mc_context.dart';
import '../theme/mc_spacing.dart';
import '../theme/mc_text_styles.dart';

/// A spinner with optional text below it, or beside it when [compact].
///
/// Takes only the space it needs. Use `McSliverCenter` or [Center] to fill a
/// page, and a `McCard` for a card. Screen readers announce the text when it
/// appears or changes; without text, label the spinner with [Semantics] if
/// nothing else says that the page is loading.
///
/// ```dart
/// const McLoading(title: '正在加载', message: '首次加载需要几秒钟');
/// const McLoading(title: '正在同步', compact: true);
/// ```
class McLoading extends StatelessWidget {
  const McLoading({super.key, this.title, this.message, this.compact = false});

  final String? title;
  final String? message;

  /// Puts a smaller spinner beside the text, for rows and toolbars.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = this.title ?? '';
    final message = this.message ?? '';
    final hasText = title.isNotEmpty || message.isNotEmpty;
    final align = compact ? TextAlign.start : TextAlign.center;

    final spinner = CupertinoActivityIndicator(
      radius: compact ? 10 : 14,
      color: context.mc.secondaryLabel,
    );
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (title.isNotEmpty)
          Text(
            title,
            textAlign: align,
            style: compact
                ? McTextStyles.subhead(context)
                      .copyWith(fontWeight: FontWeight.w600)
                : McTextStyles.navTitle(context),
          ),
        if (title.isNotEmpty && message.isNotEmpty)
          SizedBox(height: compact ? 2 : McSpacing.xxs),
        if (message.isNotEmpty)
          Text(
            message,
            textAlign: align,
            style: compact
                ? McTextStyles.footnote(context)
                : McTextStyles.muted(context),
          ),
      ],
    );

    // Merged, so the title and the message are announced together.
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.loadingSpinner,
        liveRegion: hasText,
        child: !hasText
            ? spinner
            : compact
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  spinner,
                  const SizedBox(width: McSpacing.sm),
                  Flexible(child: text),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  spinner,
                  const SizedBox(height: McSpacing.md),
                  text,
                ],
              ),
      ),
    );
  }
}

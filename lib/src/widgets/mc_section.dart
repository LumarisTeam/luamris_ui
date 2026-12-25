import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;

import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';
import '../theme/mc_text_styles.dart';
import 'mc_card.dart';
import 'mc_section_rows.dart';

/// Inset-grouped list section that looks like SwiftUI's `Section` on iOS 26.
///
/// The header lines up with the row content, and each separator starts at the
/// text of the row above it, whatever the size of its icon.
///
/// ```dart
/// McSection(
///   header: const Text('配置'),
///   trailing: McSectionAction(
///     icon: CupertinoIcons.arrow_2_circlepath,
///     label: '刷新',
///     onPressed: refresh,
///   ),
///   footer: const Text('每天自动更新一次。'),
///   children: [McListTile(...), McListTile(...)],
/// )
/// ```
class McSection extends StatelessWidget {
  const McSection({
    super.key,
    this.header,
    this.trailing,
    this.footer,
    required this.children,
    this.dividerIndent,
    this.margin,
    this.radius,
  });

  final Widget? header;

  /// Sits at the end of the header line, usually a [McSectionAction].
  final Widget? trailing;
  final Widget? footer;

  /// Usually `McListTile`s. A custom row pads itself by 16 horizontally and
  /// marks its text with [McSeparatorAnchor].
  final List<Widget> children;

  /// Overrides where separators start.
  final double? dividerIndent;

  /// Outer margin around the section, including [header] and [footer].
  final EdgeInsetsGeometry? margin;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null || trailing != null)
          McSectionHeader(title: header, trailing: trailing),
        McCard.grouped(
          radius: radius,
          child: McSectionRows(
            dividerIndent: dividerIndent,
            children: children,
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
            child: DefaultTextStyle.merge(
              style: McTextStyles.footnote(context),
              child: footer!,
            ),
          ),
      ],
    );
    return margin == null ? content : Padding(padding: margin!, child: content);
  }
}

/// Header line of a [McSection], for content that is not a list of rows, such
/// as a grid of cards.
class McSectionHeader extends StatelessWidget {
  const McSectionHeader({super.key, this.title, this.trailing});

  final Widget? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final trailing = this.trailing;
    final title = this.title == null
        ? const SizedBox.shrink()
        : Semantics(
            // Lists would otherwise merge the title with the action.
            container: true,
            header: true,
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: 17,
                height: 22 / 17,
                fontWeight: FontWeight.w600,
                color: m.secondaryLabel,
              ),
              child: this.title!,
            ),
          );
    if (trailing == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: title,
      );
    }
    // The 44pt touch target of the action already leaves room below the title.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: McSpacing.minTouchTarget),
        child: Row(
          children: [
            Expanded(child: title),
            const SizedBox(width: 12),
            // Leaves the title room when text is large.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.widthOf(context) * 0.45,
              ),
              child: trailing,
            ),
          ],
        ),
      ),
    );
  }
}

/// Accent-colored button for [McSection.trailing]: an icon, or a short text
/// when [icon] is null.
class McSectionAction extends StatelessWidget {
  const McSectionAction({
    super.key,
    this.icon,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final IconData? icon;

  /// Shown as text without [icon], and read by screen readers either way.
  final String label;
  final VoidCallback? onPressed;

  /// Shows a spinner and ignores taps.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final enabled = onPressed != null && !loading;
    final color = enabled ? m.primary : m.tertiaryLabel;
    // Read here: CupertinoButton replaces the ambient font with its own.
    final textStyle = DefaultTextStyle.of(context).style
        .copyWith(fontSize: 17, height: 22 / 17, color: color);
    final button = MergeSemantics(
      child: Semantics(
        label: label,
        enabled: enabled,
        onTap: enabled ? onPressed : null,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size.square(McSpacing.minTouchTarget),
          alignment: AlignmentDirectional.centerEnd,
          onPressed: enabled ? onPressed : null,
          child: ExcludeSemantics(
            child: loading
                ? const CupertinoActivityIndicator(radius: 9)
                : icon != null
                ? Icon(icon, size: 21, color: color)
                : Text(label, style: textStyle),
          ),
        ),
      ),
    );
    if (icon == null) return button;
    return Tooltip(message: label, excludeFromSemantics: true, child: button);
  }
}

/// Lazily built [McSection] rows for a [CustomScrollView], for lists too long
/// to build at once. Put a [McSectionHeader] in a sliver above it if needed.
class McSliverSection extends StatelessWidget {
  const McSliverSection({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final NullableIndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SliverToBoxAdapter();
    final m = context.mc;
    final radius = Radius.circular(McGlassTheme.cardRadiusOf(context));
    return DecoratedSliver(
      decoration: ShapeDecoration(
        color: m.card,
        shape: McSmoothCorners.shape(
          BorderRadius.all(radius),
          side: BorderSide(
            color: m.separator.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
        shadows: m.cardShadow,
      ),
      sliver: SliverList.builder(
        itemCount: itemCount,
        itemBuilder: (context, index) {
          final child = itemBuilder(context, index);
          if (child == null) return null;
          final first = index == 0;
          final last = index == itemCount - 1;
          // Every row has the same wrappers, so it keeps its state when it
          // stops being the last one. The clip stops a pressed end row from
          // painting over the corners of the card.
          return McSmoothCorners.clip(
            borderRadius: BorderRadius.vertical(
              top: first ? radius : Radius.zero,
              bottom: last ? radius : Radius.zero,
            ),
            child: McSectionScope(
              child: McSeparatedRow(separated: !last, child: child),
            ),
          );
        },
      ),
    );
  }
}

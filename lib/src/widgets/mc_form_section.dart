import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/mc_motion.dart';
import '../theme/mc_context.dart';
import '../theme/mc_spacing.dart';
import '../theme/mc_text_styles.dart';
import 'mc_card.dart';

// =============================================================================
// McFormSection — Apple HIG inset-grouped form section
// =============================================================================

/// Inherited configuration provided by [McFormSection] to descendant form rows
/// and [McField] widgets.
@immutable
class McFormSectionData {
  const McFormSectionData({this.labelWidth});

  /// Shared leading label width so adjacent fields align on the same column.
  final double? labelWidth;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is McFormSectionData && labelWidth == other.labelWidth;

  @override
  int get hashCode => labelWidth.hashCode;
}

class _McFormSectionScope extends InheritedWidget {
  const _McFormSectionScope({required this.data, required super.child});

  final McFormSectionData data;

  @override
  bool updateShouldNotify(covariant _McFormSectionScope oldWidget) =>
      data != oldWidget.data;
}

/// An Apple HIG inset-grouped form section (`CupertinoFormSection.insetGrouped`
/// style) with optional footnote [header] and [footer], smooth-corner surface,
/// and 0.5pt hairline dividers between rows.
///
/// Any [McField] placed inside [McFormSection] automatically switches to the
/// borderless Cupertino form-row style (`McFieldStyle.grouped`). Pass
/// [labelWidth] to align all leading labels in the section onto one vertical
/// column.
///
/// ```dart
/// McFormSection(
///   header: const Text('个人资料'),
///   footer: const Text('用于校园账号识别与通知。'),
///   labelWidth: 76,
///   children: [
///     McField.text(label: '用户名', placeholder: '必填', validator: ...),
///     McField.text(label: '邮箱', placeholder: 'name@example.com'),
///   ],
/// )
/// ```
class McFormSection extends StatelessWidget {
  const McFormSection({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.labelWidth,
    this.dividerIndent,
    this.margin,
    this.radius,
  });

  /// Optional section header displayed above the grouped card in HIG footnote
  /// style.
  final Widget? header;

  /// Optional section footer displayed below the grouped card in HIG footnote
  /// style.
  final Widget? footer;

  /// Form rows — typically [McField] and [McFormRow] widgets.
  final List<Widget> children;

  /// Optional shared width for leading labels of descendant [McField] and
  /// [McFormRow] widgets.
  final double? labelWidth;

  /// Leading indent for hairline dividers between rows. Defaults to
  /// [McSpacing.listDividerIndent] (16pt).
  final double? dividerIndent;

  /// Optional outer margin around the entire section (including header/footer).
  final EdgeInsetsGeometry? margin;

  /// Optional corner radius override for the grouped card.
  final double? radius;

  /// Returns the enclosing [McFormSectionData] if [context] is inside an
  /// [McFormSection], or `null` otherwise.
  static McFormSectionData? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_McFormSectionScope>()
        ?.data;
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final footnoteStyle = McTextStyles.footnote(context);
    final effectiveIndent = dividerIndent ?? McSpacing.listDividerIndent;

    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(
          Divider(
            height: 0.5,
            thickness: 0.5,
            indent: effectiveIndent,
            color: m.separator.withValues(alpha: 0.2),
          ),
        );
      }
    }

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                style: footnoteStyle,
                child: header!,
              ),
            ),
          ),
        McCard.grouped(
          radius: radius,
          child: _McFormSectionScope(
            data: McFormSectionData(labelWidth: labelWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
            child: DefaultTextStyle.merge(
              style: footnoteStyle,
              child: footer!,
            ),
          ),
      ],
    );

    return margin == null ? content : Padding(padding: margin!, child: content);
  }
}

// =============================================================================
// McFormRow — Apple HIG form row for switches, pickers, and custom controls
// =============================================================================

/// A Cupertino HIG form row for use inside [McFormSection].
///
/// Mirrors `CupertinoFormRow` with `luamris_ui` design tokens: enforces a 44pt
/// minimum touch height, supports a leading [prefix] label, trailing [child]
/// control (such as [CupertinoSwitch] or a picker value), optional [helper] and
/// animated [error] text, and an optional [onTap] / [showChevron].
class McFormRow extends StatelessWidget {
  const McFormRow({
    super.key,
    this.prefix,
    required this.child,
    this.helper,
    this.error,
    this.padding,
    this.prefixWidth,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.onTap,
    this.showChevron = false,
  });

  /// Optional leading label widget (typically a [Text]).
  final Widget? prefix;

  /// Primary control or value displayed in the row.
  final Widget child;

  /// Optional helper widget shown below the row when [error] is `null`.
  final Widget? helper;

  /// Optional validation error widget shown below the row in destructive red.
  final Widget? error;

  /// Inner padding of the row. Defaults to `horizontal: 16, vertical: 10`.
  final EdgeInsetsGeometry? padding;

  /// Optional fixed width for [prefix]. Falls back to [McFormSection.labelWidth].
  final double? prefixWidth;

  /// Vertical alignment between [prefix] and [child].
  final CrossAxisAlignment crossAxisAlignment;

  /// Optional tap handler (for example, opening a picker sheet).
  final VoidCallback? onTap;

  /// Whether to show a trailing Cupertino disclosure chevron.
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final reduced = McMotion.reduceMotionOf(context);
    final section = McFormSection.maybeOf(context);
    final effectivePrefixWidth = prefixWidth ?? section?.labelWidth;
    final effectivePadding =
        padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 10);

    Widget? leadingWidget;
    if (prefix != null) {
      leadingWidget = DefaultTextStyle.merge(
        style: McTextStyles.callout(context),
        child: IconTheme.merge(
          data: IconThemeData(size: 18, color: m.secondaryLabel),
          child: prefix!,
        ),
      );
      if (effectivePrefixWidth != null) {
        leadingWidget = SizedBox(
          width: effectivePrefixWidth,
          child: leadingWidget,
        );
      }
    }

    final mainRow = Row(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        if (leadingWidget != null) ...[
          leadingWidget,
          const SizedBox(width: McSpacing.sm),
        ],
        Expanded(
          child: Align(
            alignment: prefix != null
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: DefaultTextStyle.merge(
              style: McTextStyles.callout(context),
              child: child,
            ),
          ),
        ),
        if (showChevron) ...[
          const SizedBox(width: 6),
          Icon(
            CupertinoIcons.chevron_right,
            size: 16,
            color: m.tertiaryLabel,
          ),
        ],
      ],
    );

    final rowContent = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: McSpacing.minTouchTarget),
      child: Padding(
        padding: effectivePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            mainRow,
            if (helper != null && error == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: DefaultTextStyle.merge(
                  style: McTextStyles.footnote(context),
                  child: helper!,
                ),
              ),
            AnimatedSize(
              duration: reduced
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              curve: McMotion.curveE,
              alignment: Alignment.topLeft,
              child: error == null
                  ? const SizedBox(width: double.infinity)
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: reduced ? 1 : 0, end: 1),
                      duration: const Duration(milliseconds: 150),
                      curve: McMotion.curveE,
                      builder: (context, t, child) => Opacity(
                        opacity: t.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, 6 * (1 - t)),
                          child: child,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: m.destructive,
                          ),
                          child: error!,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return rowContent;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: rowContent,
    );
  }
}

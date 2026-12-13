import 'package:cupertino_ui/cupertino_ui.dart';

import '../theme/mc_context.dart';
import '../theme/mc_radii.dart';
import '../theme/mc_smooth_corners.dart';
import '../theme/mc_spacing.dart';
import 'mc_list_tile.dart';

/// A single icon + text metadata entry displayed inside [McEventTile].
@immutable
class McEventMeta {
  const McEventMeta({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;
}

/// An Apple HIG event list tile with a leading smooth-cornered color bar,
/// title, structured metadata rows, and Cupertino ripple-free press highlight.
///
/// Designed for schedules, classes, exams, meetings, and timeline items inside
/// [McCard.grouped] / [McCard.groupedList].
class McEventTile extends StatelessWidget {
  const McEventTile({
    super.key,
    required this.accentColor,
    required this.title,
    this.metaRows = const [],
    this.trailing,
    this.showChevron = false,
    this.onTap,
    this.onLongPress,
    this.accentBarKey,
    this.accentBarHeight = 52.0,
    this.accentBarWidth = 5.0,
    this.borderRadius = BorderRadius.zero,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: McSpacing.lg,
      vertical: McSpacing.sm,
    ),
  });

  /// Color of the leading vertical indicator bar.
  final Color accentColor;

  /// Primary event title.
  final String title;

  /// Rows of metadata items below [title]. Each inner list renders as a single
  /// horizontal row (for example: `[time]` on row 1, `[location, seat]` on
  /// row 2). Empty rows are ignored.
  final List<List<McEventMeta>> metaRows;

  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Optional key attached to the leading accent color bar (useful for widget
  /// tests asserting the resolved color).
  final Key? accentBarKey;

  final double accentBarHeight;
  final double accentBarWidth;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final nonEmptyRows = [
      for (final row in metaRows)
        if (row.isNotEmpty) row,
    ];

    return McListTile(
      borderRadius: borderRadius,
      contentPadding: contentPadding,
      onTap: onTap,
      onLongPress: onLongPress,
      trailing: trailing,
      showChevron: showChevron,
      leading: Container(
        key: accentBarKey,
        width: accentBarWidth,
        height: accentBarHeight,
        decoration: ShapeDecoration(
          color: accentColor,
          shape: McSmoothCorners.shape(McRadii.xsBorder),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.41,
          color: m.foreground,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: nonEmptyRows.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: McSpacing.xxs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < nonEmptyRows.length; i++) ...[
                    if (i > 0) const SizedBox(height: McSpacing.xxs),
                    _McEventMetaRow(items: nonEmptyRows[i]),
                  ],
                ],
              ),
            ),
    );
  }
}

class _McEventMetaRow extends StatelessWidget {
  const _McEventMetaRow({required this.items});

  final List<McEventMeta> items;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    if (items.length == 1) {
      final item = items.first;
      final color = item.color ?? m.secondaryLabel;
      return Row(
        children: [
          Icon(item.icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              item.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: color,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Wrap(
      spacing: McSpacing.md,
      runSpacing: McSpacing.xxs,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: 16, color: item.color ?? m.secondaryLabel),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: item.color ?? m.secondaryLabel,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

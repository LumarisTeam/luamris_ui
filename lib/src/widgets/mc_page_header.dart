import 'package:material_ui/material_ui.dart';

import 'mc_glass_action_group.dart';

/// Header of a main tab page: title on the left, actions on the right.
///
/// It has the height and margins of a `McAppBar` with `isMainPage`, so titles
/// and buttons stay put when switching tabs.
class McPageHeader extends StatelessWidget {
  const McPageHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.actions = const [],
  });

  static const TextStyle titleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  final String? title;

  /// Replaces [title], for example with a picker.
  final Widget? titleWidget;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kToolbarHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: titleWidget ?? Text(title ?? '', style: titleStyle),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: 12),
              McGlassActionGroup(children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

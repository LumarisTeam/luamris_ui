import 'package:material_ui/material_ui.dart';

import '../theme/mc_glass.dart';

/// Marks a page that shows a WebView or another native view.
///
/// Shaders cannot sample native views, so dialogs, menus and toasts above them
/// use frosted glass; page text would show straight through otherwise. The app
/// bar does not cover the view and keeps the ambient style.
class McPlatformViewScope extends InheritedWidget {
  McPlatformViewScope._({required this.barStyle, required Widget page})
    : super(
        child: McGlassTheme(style: McGlassStyle.frosted, child: page),
      );

  static Widget wrap(Widget page) => Builder(
    builder: (context) => McPlatformViewScope._(
      barStyle: McGlassTheme.styleOf(context),
      page: page,
    ),
  );

  final McGlassStyle barStyle;

  static McGlassStyle barStyleOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<McPlatformViewScope>()
          ?.barStyle ??
      McGlassTheme.styleOf(context);

  @override
  bool updateShouldNotify(McPlatformViewScope oldWidget) =>
      barStyle != oldWidget.barStyle;
}

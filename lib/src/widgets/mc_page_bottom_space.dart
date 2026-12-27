import 'package:cupertino_ui/cupertino_ui.dart';

/// Tells the slivers of an `McPageScaffold` how much space the page appends
/// after them to keep clear of its bottom bars and the keyboard.
class McPageBottomSpace extends InheritedWidget {
  const McPageBottomSpace({
    super.key,
    required this.height,
    required super.child,
  });

  final double height;

  /// Outside of an `McPageScaffold`, the bottom safe area.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<McPageBottomSpace>()?.height ??
      MediaQuery.paddingOf(context).bottom;

  @override
  bool updateShouldNotify(McPageBottomSpace oldWidget) =>
      height != oldWidget.height;
}

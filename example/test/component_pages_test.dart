import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:example/pages/bottom_sheet_demo.dart';
import 'package:example/pages/buttons_demo.dart';
import 'package:example/pages/cards_demo.dart';
import 'package:example/pages/controls_demo.dart';
import 'package:example/pages/empty_demo.dart';
import 'package:example/pages/fields_demo.dart';
import 'package:example/pages/navigation_demo.dart';
import 'package:example/pages/popover_menu_demo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';

Widget _app(Widget page) => CupertinoApp(
  builder: (context, child) => McThemeData.wrap(child: child!),
  home: page,
);

void main() {
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final liquid in [true, false]) {
    for (final page in const [
      BottomSheetDemo(),
      ButtonsDemo(),
      CardsDemo(),
      ControlsDemo(),
      EmptyDemo(),
      FieldsDemo(),
      NavigationDemo(),
      PopoverMenuDemo(),
    ]) {
      testWidgets('${page.runtimeType} fits 320pt, glass: $liquid', (
        tester,
      ) async {
        McGlassTheme.debugLiquidSupportedOverride = liquid;
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(_app(page));
        await tester.pump(const Duration(seconds: 1));
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('every navigation example opens and goes back', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const NavigationDemo()));
    for (final (row, content, close) in [
      ('大标题页面', '课程 1', find.byIcon(CupertinoIcons.chevron_back)),
      ('标签页面', '大一课程 1', find.byIcon(CupertinoIcons.chevron_back)),
      (
        '页面路由 McPageRoute',
        '边缘右滑返回测试',
        find.byIcon(CupertinoIcons.chevron_back),
      ),
      ('自适应导航 McAdaptiveNavigationShell', '课表', find.text('退出预览')),
    ]) {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      expect(find.text(content), findsWidgets, reason: row);
      await tester.tap(close.hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('页面与导航'), findsOneWidget, reason: row);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('sheets stack and the action sheet closes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const BottomSheetDemo()));
    await tester.tap(find.text('打开卡片堆叠 Sheet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('再叠加一层 (#2)'));
    await tester.pumpAndSettle();
    expect(find.text('堆叠模态页 #2'), findsOneWidget);
    await tester.tap(find.text('关闭').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('关闭').hitTestable());
    await tester.pumpAndSettle();

    await tester.tap(find.text('打开操作表'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('选择应用的显示模式'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

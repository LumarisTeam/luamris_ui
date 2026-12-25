import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';

import 'package:example/main.dart';
import 'package:example/settings.dart';

void _useSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    // Liquid Glass draws the labels a second time, inside its indicator.
    find
        .descendant(of: find.byType(McBottomBar), matching: find.text(label))
        .first,
  );
  await tester.pumpAndSettle();
}

/// Scrolls the visible page until [finder] can be tapped.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

McTheme _theme(WidgetTester tester) =>
    tester.element(find.byType(McBottomBar)).mc;

void main() {
  tearDown(() {
    McGlassTheme.debugLiquidSupportedOverride = null;
    exampleSettings
      ..liquidGlass = true
      ..appearance = ExampleAppearance.system
      ..accent = ExampleAccent.blue
      ..textScale = 1;
  });

  testWidgets('the bottom bar switches between the three parts', (
    tester,
  ) async {
    _useSize(tester, const Size(390, 844));
    await tester.pumpWidget(const ExampleApp());
    for (final group in ['基础组件', '输入', '弹出与反馈', '导航与布局']) {
      expect(find.text(group), findsOneWidget);
    }

    await _openTab(tester, '样式');
    expect(find.text('主题色'), findsOneWidget);
    expect(find.text('基础组件'), findsNothing);

    await _openTab(tester, '综合');
    expect(find.text('高等数学'), findsOneWidget);
  });

  testWidgets('a component opens above the bottom bar', (tester) async {
    _useSize(tester, const Size(390, 844));
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.text('按钮 McButton'));
    // Its loading button never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('确认提交'), findsOneWidget);
    expect(find.byType(McBottomBar), findsNothing);
  });

  testWidgets('the style page restyles the whole example', (tester) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    _useSize(tester, const Size(390, 844));
    await tester.pumpWidget(const ExampleApp());
    await _openTab(tester, '样式');
    bool isLiquid() =>
        McGlassTheme.isLiquid(tester.element(find.byType(McBottomBar)));

    expect(isLiquid(), isTrue);
    await tester.tap(find.byType(McSwitch));
    await tester.pumpAndSettle();
    expect(isLiquid(), isFalse);
    expect(tester.widget<McSwitch>(find.byType(McSwitch)).value, isFalse);

    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();
    expect(_theme(tester).brightness, Brightness.dark);

    await _reveal(tester, find.text('粉色'));
    await tester.tap(find.text('粉色'));
    await tester.pumpAndSettle();
    expect(_theme(tester).primary, ExampleAccent.pink.dark);
    expect(
      McBottomBar.selectedColorOf(tester.element(find.byType(McBottomBar))),
      ExampleAccent.pink.dark,
    );
  });

  testWidgets('the glass switch is off where glass is unsupported', (
    tester,
  ) async {
    McGlassTheme.debugLiquidSupportedOverride = false;
    _useSize(tester, const Size(390, 844));
    await tester.pumpWidget(const ExampleApp());
    await _openTab(tester, '样式');
    final glass = tester.widget<McSwitch>(find.byType(McSwitch));
    expect(glass.value, isFalse);
    expect(glass.onChanged, isNull);
    expect(find.textContaining('需要 iOS 26'), findsOneWidget);
  });

  testWidgets('the showcase adds and deletes a course', (tester) async {
    _useSize(tester, const Size(390, 844));
    await tester.pumpWidget(const ExampleApp());
    await _openTab(tester, '综合');

    await tester.tap(find.bySemanticsLabel('添加课程'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoTextField).first, '机器学习');
    await tester.pump();
    await tester.tap(find.widgetWithText(McButton, '添加'));
    await tester.pumpAndSettle();
    expect(find.text('机器学习'), findsOneWidget);

    await _reveal(tester, find.text('机器学习'));
    await tester.drag(find.text('机器学习'), const Offset(-160, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除').last);
    await tester.pumpAndSettle();
    expect(find.text('机器学习'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('desktop keeps the sidebar visible while switching previews', (
    tester,
  ) async {
    _useSize(tester, const Size(1280, 800));
    await tester.pumpWidget(const ExampleApp());

    expect(find.byType(McSidebar), findsOneWidget);
    expect(find.text('确认提交'), findsOneWidget);
    await tester.tap(find.text('卡片 McCard'));
    await tester.pumpAndSettle();
    expect(find.byType(McSidebar), findsOneWidget);
    expect(find.text('确认提交'), findsNothing);
    expect(find.text('分组行一'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final liquid in [true, false]) {
    testWidgets('tabs fit a narrow screen with large text, glass: $liquid', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = liquid;
      exampleSettings.textScale = 1.6;
      _useSize(tester, const Size(320, 640));
      await tester.pumpWidget(const ExampleApp());
      for (final tab in ['组件', '样式', '综合']) {
        await _openTab(tester, tab);
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        for (
          var offset = 0.0;
          offset < position.maxScrollExtent;
          offset += 500
        ) {
          position.jumpTo(offset);
          await tester.pump();
        }
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  }
}

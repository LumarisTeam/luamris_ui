import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: McThemeData.materialTheme(McColors.light),
    home: Scaffold(body: Center(child: child)),
  ),
);

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(McEmpty)).height;

void main() {
  testWidgets('card: false drops the glass card and its padding', (
    tester,
  ) async {
    for (final liquid in [false, true]) {
      McGlassTheme.debugLiquidSupportedOverride = liquid;
      addTearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);
      for (final build in <McEmpty Function(bool card)>[
        (card) => McEmpty.placeholder(
          icon: CupertinoIcons.tray,
          title: '暂无数据',
          card: card,
        ),
        (card) =>
            McEmpty.retry(title: '加载失败', onRetry: () async {}, card: card),
      ]) {
        await _pump(tester, build(true));
        expect(find.byType(McCard), findsOneWidget);
        final withCard = _height(tester);

        await _pump(tester, build(false));
        expect(find.byType(McCard), findsNothing);
        expect(_height(tester), withCard - 56);
      }
    }
  });

  testWidgets('a missing description leaves no blank line', (tester) async {
    Future<double> heightOf(String? description) async {
      await _pump(
        tester,
        McEmpty.placeholder(
          icon: CupertinoIcons.tray,
          title: '暂无数据',
          description: description,
          card: false,
        ),
      );
      return _height(tester);
    }

    final title = await heightOf(null);
    expect(title, 64 + 16 + tester.getSize(find.text('暂无数据')).height);
    expect(await heightOf(''), title);
    expect(await heightOf('稍后再来'), greaterThan(title));
    expect(find.text('稍后再来'), findsOneWidget);
  });

  testWidgets('retry runs the callback without a card', (tester) async {
    var retries = 0;
    await _pump(
      tester,
      McEmpty.retry(
        title: '加载失败',
        retryLabel: '重试',
        onRetry: () async => retries++,
        card: false,
      ),
    );
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    expect(retries, 1);
  });
}

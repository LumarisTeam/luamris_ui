import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A phone with a notch and a home indicator, unless [bottom] is 0.
Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  double bottom = 34,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: 47, bottom: bottom);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: McThemeData.materialTheme(McColors.light), home: page),
  );
}

Widget _body(Widget child) => Scaffold(body: Center(child: child));

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position;

void main() {
  group('McLoading', () {
    final spinner = find.byType(CupertinoActivityIndicator);

    testWidgets('puts the text below the spinner', (tester) async {
      await _pump(
        tester,
        _body(const McLoading(title: '正在加载', message: '请稍候')),
      );
      expect(
        tester.getTopLeft(find.text('正在加载')).dy,
        greaterThan(tester.getBottomLeft(spinner).dy),
      );
      expect(
        tester.getTopLeft(find.text('请稍候')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text('正在加载')).dy),
      );
      expect(tester.getSize(find.byType(McLoading)).height, lessThan(200));
    });

    testWidgets('puts the text after the spinner when compact', (tester) async {
      for (final direction in TextDirection.values) {
        await _pump(
          tester,
          _body(
            Directionality(
              textDirection: direction,
              child: const McLoading(title: '正在加载', compact: true),
            ),
          ),
        );
        final text = tester.getRect(find.text('正在加载'));
        final indicator = tester.getRect(spinner);
        expect(text.center.dy, moreOrLessEquals(indicator.center.dy));
        expect(
          direction == TextDirection.ltr
              ? text.left - indicator.right
              : indicator.left - text.right,
          McSpacing.sm,
        );
      }
    });

    testWidgets('takes only the space of the spinner without text', (
      tester,
    ) async {
      await _pump(tester, _body(const McLoading(title: '')));
      expect(tester.getSize(find.byType(McLoading)), tester.getSize(spinner));
    });

    testWidgets('announces its text as one live region', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final compact in [false, true]) {
        await _pump(
          tester,
          _body(McLoading(title: '正在加载', message: '请稍候', compact: compact)),
        );
        final node = tester.getSemantics(find.byType(McLoading));
        expect(node, isSemantics(label: '正在加载\n请稍候', isLiveRegion: true));
        expect(node.childrenCount, 0);
        expect(node.role, SemanticsRole.loadingSpinner);
      }

      await _pump(tester, _body(const McLoading()));
      final node = tester.getSemantics(find.byType(McLoading));
      expect(node, isSemantics(label: '', isLiveRegion: false));
      expect(node.role, SemanticsRole.loadingSpinner);
      semantics.dispose();
    });

    testWidgets('wraps large text on a narrow phone', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      for (final compact in [false, true]) {
        await _pump(
          tester,
          _body(
            McLoading(
              title: '正在同步你的课程表和考试安排',
              message: '首次同步需要从教务系统读取全部数据，请不要离开',
              compact: compact,
            ),
          ),
          size: const Size(320, 568),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('works in a CupertinoApp without a Material theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        const CupertinoApp(
          home: Center(child: McLoading(title: '正在加载')),
        ),
      );
      expect(find.text('正在加载'), findsOneWidget);
    });
  });

  group('McSliverCenter', () {
    const box = SizedBox(key: Key('box'), width: 100, height: 100);

    for (final bottom in [0.0, 34.0]) {
      testWidgets('centers in the free space with a bottom inset of $bottom', (
        tester,
      ) async {
        await _pump(
          tester,
          const McPageScaffold(
            title: '消息',
            slivers: [
              SliverToBoxAdapter(child: SizedBox(key: Key('top'), height: 60)),
              McSliverCenter(child: box),
            ],
          ),
          bottom: bottom,
        );
        final top = tester.getBottomLeft(find.byKey(const Key('top'))).dy;
        final center = tester.getCenter(find.byKey(const Key('box')));
        expect(center.dx, 195);
        expect(center.dy, moreOrLessEquals((top + 844 - bottom) / 2));
        expect(_position(tester).maxScrollExtent, moreOrLessEquals(0));
      });
    }

    testWidgets('centers above a tab bar', (tester) async {
      await _pump(
        tester,
        const McPageScaffold(
          title: '消息',
          navigationBarStyle: McNavigationBarStyle.compact,
          bottomNavigationBar: SizedBox(key: Key('bar'), height: 90),
          slivers: [McSliverCenter(child: box)],
        ),
      );
      final top = tester.getBottomLeft(find.byType(McAppBar)).dy;
      final bar = tester.getTopLeft(find.byKey(const Key('bar'))).dy;
      expect(
        tester.getCenter(find.byKey(const Key('box'))).dy,
        moreOrLessEquals((top + bar) / 2),
      );
      expect(_position(tester).maxScrollExtent, moreOrLessEquals(0));
    });

    testWidgets('centers above a floating bottom bar', (tester) async {
      await _pump(
        tester,
        const McPageScaffold(
          title: '消息',
          navigationBarStyle: McNavigationBarStyle.compact,
          bottomBar: SizedBox(height: 50),
          slivers: [McSliverCenter(child: box)],
        ),
      );
      final top = tester.getBottomLeft(find.byType(McAppBar)).dy;
      expect(
        tester.getCenter(find.byKey(const Key('box'))).dy,
        moreOrLessEquals((top + 844 - 34 - 120) / 2),
      );
      expect(_position(tester).maxScrollExtent, moreOrLessEquals(0));
    });

    testWidgets('a taller child scrolls to its end', (tester) async {
      await _pump(
        tester,
        const McPageScaffold(
          title: '消息',
          slivers: [
            McSliverCenter(child: SizedBox(key: Key('box'), height: 1500)),
          ],
        ),
      );
      final position = _position(tester);
      expect(position.maxScrollExtent, greaterThan(0));
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(
        tester.getBottomLeft(find.byKey(const Key('box'))).dy,
        moreOrLessEquals(844 - 34),
      );
    });
  });
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

List<String> _tags(int count) => [for (var i = 0; i < count; i++) '标签$i'];

Widget _app(
  Widget bar, {
  McGlassStyle style = McGlassStyle.frosted,
  McColors colors = McColors.light,
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
  bool reduceMotion = false,
  bool cupertino = false,
}) {
  Widget wrap(BuildContext context, Widget? child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: Directionality(
      textDirection: textDirection,
      child: McGlassTheme(
        style: style,
        child: McThemeData.wrap(colors: colors, child: child!),
      ),
    ),
  );
  final home = Align(alignment: Alignment.topCenter, child: bar);
  return cupertino
      ? CupertinoApp(builder: wrap, home: home)
      : MaterialApp(builder: wrap, home: home);
}

void _phone(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 640);
  addTearDown(tester.view.reset);
}

Rect _tab(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
);

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

void _expectOnScreen(WidgetTester tester, String label) {
  final rect = _tab(tester, label);
  expect(rect.left, greaterThanOrEqualTo(-0.01));
  expect(rect.right, lessThanOrEqualTo(320.01));
}

void main() {
  setUp(() => McGlassTheme.debugLiquidSupportedOverride = true);
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final style in McGlassStyle.values) {
    testWidgets('$style: same geometry as the bar with a TabController', (
      tester,
    ) async {
      _phone(tester);
      final controller = TabController(length: 3, vsync: tester);
      addTearDown(controller.dispose);
      List<Rect> layout() => [
        tester.getRect(find.byType(McTabBar)),
        for (final label in _tags(3)) ...[
          _tab(tester, label),
          tester.getRect(find.text(label)),
        ],
      ];
      await tester.pumpWidget(
        _app(
          Center(
            heightFactor: 1,
            child: McTabBar(controller: controller, labels: _tags(3)),
          ),
          style: style,
        ),
      );
      final existing = layout();
      expect(existing.first.height, style == McGlassStyle.liquid ? 46 : 48);
      expect(existing[1].height, greaterThanOrEqualTo(44));
      if (style == McGlassStyle.liquid) {
        // The capsule is 38pt high, 4pt from the edges.
        expect(
          find.descendant(
            of: find.byType(McTabBar),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.painter.runtimeType.toString() == '_IndicatorPainter',
            ),
          ),
          paints..rrect(
            rrect: RRect.fromLTRBR(
              0,
              4,
              _tab(tester, '标签0').width,
              42,
              const Radius.circular(19),
            ),
          ),
        );
      }

      await tester.pumpWidget(
        _app(
          McTabBar.controlled(
            labels: _tags(3),
            selectedIndex: 0,
            onSelected: (_) {},
          ),
          style: style,
        ),
      );
      await tester.pumpAndSettle();
      final controlled = layout();
      expect(controlled.first.height, existing.first.height);
      expect(controlled.skip(1), existing.skip(1));
    });

    for (final cupertino in [false, true]) {
      testWidgets('$style: taps and semantics, cupertino: $cupertino', (
        tester,
      ) async {
        _phone(tester);
        final handle = tester.ensureSemantics();
        final taps = <int>[];
        var selected = 0;
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) => _app(
              McTabBar.controlled(
                labels: _tags(3),
                selectedIndex: selected,
                onSelected: (index) {
                  taps.add(index);
                  setState(() => selected = index);
                },
              ),
              style: style,
              cupertino: cupertino,
              textScale: 2,
            ),
          ),
        );
        await tester.pumpAndSettle();
        SemanticsFinder tab(int index) =>
            find.semantics.byLabel(RegExp('^标签$index'));
        expect(
          tab(0),
          isSemantics(isButton: true, isSelected: true, hasTapAction: true),
        );
        await tester.tap(find.text('标签1'));
        await tester.pumpAndSettle();
        // The selected tab again: hosts scroll to top.
        await tester.tap(find.text('标签1'));
        await tester.pumpAndSettle();
        expect(taps, [1, 1]);
        expect(tab(0), isSemantics(isButton: true, isSelected: false));
        expect(tab(1), isSemantics(isButton: true, isSelected: true));
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }

    testWidgets('$style: a rejected selection does not move the bar', (
      tester,
    ) async {
      final taps = <int>[];
      await tester.pumpWidget(
        _app(
          McTabBar.controlled(
            labels: _tags(3),
            selectedIndex: 0,
            onSelected: taps.add,
          ),
          style: style,
        ),
      );
      await tester.tap(find.text('标签2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final controller = tester.widget<TabBar>(find.byType(TabBar)).controller!;
      expect(taps, [2]);
      expect(controller.index, 0);
      expect(controller.animation!.value, 0);
      await tester.pumpAndSettle();
      expect(controller.animation!.value, 0);
    });

    for (final direction in TextDirection.values) {
      testWidgets('$style: reveals the selected tab in $direction', (
        tester,
      ) async {
        _phone(tester);
        Future<void> show(int count, int selected) async {
          await tester.pumpWidget(
            _app(
              McTabBar.controlled(
                labels: _tags(count),
                selectedIndex: selected,
                onSelected: (_) {},
              ),
              style: style,
              textDirection: direction,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          _expectOnScreen(tester, '标签$selected');
        }

        await show(20, 15);
        expect(_offset(tester), greaterThan(0));
        await show(20, 1);
        await show(20, 19);
        // Fewer, more, none and some tabs again.
        await show(3, 2);
        await show(30, 29);
      });
    }

    testWidgets('$style: labels change in number during an animation', (
      tester,
    ) async {
      _phone(tester);
      Widget bar(int count, int selected) => _app(
        McTabBar.controlled(
          labels: _tags(count),
          selectedIndex: selected,
          onSelected: (_) {},
          trailing: const SizedBox(width: 30),
        ),
        style: style,
      );
      await tester.pumpWidget(bar(10, 0));
      for (final (count, selected) in [(10, 9), (2, 1), (12, 11), (0, 0)]) {
        await tester.pumpWidget(bar(count, selected));
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
      }
      expect(tester.getSize(find.byType(McTabBar)).height, greaterThan(44));
      await tester.pumpWidget(bar(4, 3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('标签3'), findsOneWidget);
    });
  }

  testWidgets('trailing follows the last tab and stays tappable', (
    tester,
  ) async {
    _phone(tester);
    var retries = 0;
    await tester.pumpWidget(
      _app(
        McTabBar.controlled(
          labels: _tags(10),
          selectedIndex: 0,
          onSelected: (_) {},
          trailing: CupertinoButton(
            onPressed: () => retries++,
            child: const Text('重试'),
          ),
        ),
      ),
    );
    expect(tester.getRect(find.text('重试')).left, greaterThan(320));
    await tester.drag(find.byType(McTabBar), const Offset(-2000, 0));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(CupertinoButton)).left,
      greaterThanOrEqualTo(_tab(tester, '标签9').right),
    );
    await tester.tap(find.text('重试'));
    expect(retries, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('a rebuild with equal labels keeps the scroll position', (
    tester,
  ) async {
    _phone(tester);
    Widget bar() => _app(
      McTabBar.controlled(
        labels: _tags(20),
        selectedIndex: 0,
        onSelected: (_) {},
      ),
    );
    await tester.pumpWidget(bar());
    await tester.drag(find.byType(McTabBar), const Offset(-300, 0));
    await tester.pumpAndSettle();
    final offset = _offset(tester);
    expect(offset, greaterThan(0));
    await tester.pumpWidget(bar());
    await tester.pumpAndSettle();
    expect(_offset(tester), offset);
  });

  testWidgets('does not scroll the page around it', (tester) async {
    _phone(tester);
    final page = ScrollController();
    addTearDown(page.dispose);
    Widget app(int selected) => _app(
      ListView(
        controller: page,
        children: [
          const SizedBox(height: 300),
          McTabBar.controlled(
            labels: _tags(20),
            selectedIndex: selected,
            onSelected: (_) {},
          ),
          const SizedBox(height: 1000),
        ],
      ),
    );
    await tester.pumpWidget(app(0));
    await tester.pumpWidget(app(15));
    await tester.pumpAndSettle();
    _expectOnScreen(tester, '标签15');
    expect(page.offset, 0);
  });

  testWidgets('reduced motion moves without an animation', (tester) async {
    _phone(tester);
    Widget bar(int selected) => _app(
      McTabBar.controlled(
        labels: _tags(20),
        selectedIndex: selected,
        onSelected: (_) {},
      ),
      reduceMotion: true,
      colors: McColors.dark,
    );
    await tester.pumpWidget(bar(0));
    await tester.pumpWidget(bar(15));
    await tester.pump();
    _expectOnScreen(tester, '标签15');
    expect(
      tester.widget<TabBar>(find.byType(TabBar)).controller!.animation!.value,
      15,
    );
  });

  for (final style in McGlassStyle.values) {
    testWidgets('$style: fits McAppBar.bottom', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _app(
          Scaffold(
            appBar: McAppBar(
              title: '首页',
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(kTextTabBarHeight),
                child: McTabBar.controlled(
                  labels: _tags(12),
                  selectedIndex: 11,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
          style: style,
          textScale: 2,
          cupertino: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      _expectOnScreen(tester, '标签11');
    });
  }

  testWidgets('empty labels accept any index', (tester) async {
    Widget bar(List<String> labels, int index) => _app(
      McTabBar.controlled(
        labels: labels,
        selectedIndex: index,
        onSelected: (_) {},
      ),
    );
    await tester.pumpWidget(bar(const [], -1));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(bar(_tags(3), 1));
    await tester.pumpAndSettle();
    expect(find.text('标签1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long label leaves room for other tabs', (tester) async {
    _phone(tester);
    final long = '很长的标签' * 12;
    await tester.pumpWidget(
      _app(
        McTabBar.controlled(
          labels: ['热榜', long],
          selectedIndex: 1,
          onSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_tab(tester, long).width, lessThanOrEqualTo(192));
    _expectOnScreen(tester, '热榜');
  });

  testWidgets('a bar with a controller works in a bare CupertinoApp', (
    tester,
  ) async {
    final controller = TabController(length: 2, vsync: tester);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        // Material, because TabBar draws ink.
        Material(
          child: McTabBar(controller: controller, labels: _tags(2)),
        ),
        cupertino: true,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('标签0'), findsOneWidget);
  });

  testWidgets('a bare CupertinoApp keeps its text direction', (tester) async {
    await tester.pumpWidget(
      _app(
        McTabBar.controlled(
          labels: _tags(2),
          selectedIndex: 0,
          onSelected: (_) {},
        ),
        cupertino: true,
        textDirection: TextDirection.rtl,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('标签0')).dx,
      greaterThan(tester.getCenter(find.text('标签1')).dx),
    );
  });
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:luamris_ui/src/widgets/mc_menu_highlight.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: McThemeData.materialTheme(McColors.light),
  builder: (context, page) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: page!,
  ),
  home: Scaffold(
    body: Align(alignment: const Alignment(0, -0.5), child: child),
  ),
);

Widget _menu(ValueChanged<String> onSelected) => McPopoverMenu<String>(
  items: const [
    McPopoverMenuItem(value: 'a', label: 'A'),
    McPopoverMenuItem(value: 'b', label: 'B'),
    McPopoverMenuItem(value: 'off', label: 'Off', enabled: false),
    McPopoverMenuItem(value: 'c', label: 'C'),
  ],
  onSelected: onSelected,
  child: const SizedBox(width: 200, height: 48, child: Text('open')),
);

McMenuHighlight _highlight(WidgetTester tester) =>
    tester.widget(find.byType(McMenuHighlight));

/// The painted highlight, or null while invisible.
Rect? _painted(WidgetTester tester) {
  Rect? rect;
  final paint = tester.renderObject(
    find.descendant(
      of: find.byType(McMenuHighlight),
      matching: find.byType(CustomPaint),
    ),
  );
  final matches = paints
    ..something((method, arguments) {
      if (method != #drawRSuperellipse) return false;
      final shape = arguments[0] as RSuperellipse;
      rect = shape.outerRect;
      return true;
    });
  return (matches as Matcher).matches(paint, {}) ? rect : null;
}

void main() {
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  group('Liquid Glass', () {
    setUp(() => McGlassTheme.debugLiquidSupportedOverride = true);

    testWidgets('the highlight stretches between rows, then settles', (
      tester,
    ) async {
      final selected = <String>[];
      await tester.pumpWidget(_app(_menu(selected.add)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(_painted(tester), isNull);

      // It appears on touch-down, before any movement.
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pumpAndSettle();
      final first = _painted(tester)!;
      expect(first.height, closeTo(44, 0.5));

      await gesture.moveTo(tester.getCenter(find.text('B')));
      var tallest = 0.0;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        tallest = tallest > _painted(tester)!.height
            ? tallest
            : _painted(tester)!.height;
      }
      expect(tallest, greaterThan(first.height + 8));

      await tester.pumpAndSettle();
      expect(_painted(tester)!.top, closeTo(first.top + 44, 0.5));
      expect(_painted(tester)!.height, closeTo(44, 0.5));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(selected, ['b']);
    });

    testWidgets('it fades out over a disabled row and outside', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(_app(_menu(selected.add)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await gesture.moveTo(tester.getCenter(find.text('Off')));
      await tester.pumpAndSettle();
      expect(_painted(tester), isNull);
      await gesture.moveTo(tester.getCenter(find.text('C')));
      await tester.pumpAndSettle();
      expect(_painted(tester), isNotNull);
      await gesture.moveTo(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(_painted(tester), isNull);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('the panel leans toward the finger and springs back', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_menu((_) {})));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      double bottom() => tester.getBottomLeft(find.byType(McGlass)).dy;
      final rest = bottom();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await gesture.moveTo(tester.getCenter(find.text('C')));
      await tester.pumpAndSettle();
      expect(bottom(), greaterThan(rest + 4));
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(bottom(), closeTo(rest, 0.5));
    });

    testWidgets('following the finger inside a row does not rebuild rows', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_menu((_) {})));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      double bottom() => tester.getBottomLeft(find.byType(McGlass)).dy;
      final start = tester.getCenter(find.text('C'));
      final gesture = await tester.startGesture(start);
      await gesture.moveTo(start - const Offset(0, 19));
      await tester.pumpAndSettle();
      final before = bottom();

      final rebuilt = <String>[];
      debugOnRebuildDirtyWidget = (element, _) =>
          rebuilt.add('${element.widget.runtimeType}');
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      for (var dy = -18.0; dy <= 18; dy += 6) {
        await gesture.moveTo(start + Offset(0, dy));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      debugOnRebuildDirtyWidget = null;

      expect(bottom(), greaterThan(before + 1));
      expect(rebuilt, contains('OffsetSpringBuilder'));
      expect(rebuilt, isNot(contains('_McPopoverMenuRow')));
      await gesture.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets('a page can cover the menu while the panel is pulled', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: Scaffold(body: Center(child: _menu((_) {}))),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await gesture.moveTo(const Offset(5, 5));
      await tester.pump(const Duration(milliseconds: 50));
      navigator.currentState!.pushReplacement<void, void>(
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => const Text('page'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      // The old trigger is gone; its finger may still move and lift.
      await gesture.moveTo(const Offset(5, 60));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a plain tap still selects', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(_app(_menu(selected.add)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(selected, ['b']);
    });

    testWidgets('reduced motion moves the highlight without a spring', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_menu((_) {}), reduceMotion: true));
      await tester.tap(find.text('open'));
      await tester.pump();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump();
      final first = _painted(tester)!;
      await gesture.moveTo(tester.getCenter(find.text('B')));
      await tester.pump();
      expect(_painted(tester)!.top, closeTo(first.top + 44, 0.01));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('context menu: hold, slide onto an action and release', (
      tester,
    ) async {
      var taps = 0;
      final ran = <String>[];
      final view = _app(
        McContextMenu(
          actions: [
            McContextMenuAction(
              label: 'Delete',
              isDestructive: true,
              onPressed: () => ran.add('delete'),
            ),
            McContextMenuAction(label: 'Pin', onPressed: () => ran.add('pin')),
          ],
          child: SizedBox(
            width: 160,
            height: 80,
            child: McCard.elevated(
              onPressed: () => taps++,
              child: const Text('card'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(view);
      expect(find.byType(CupertinoContextMenu), findsNothing);

      // The child keeps its own tap.
      await tester.tap(find.text('card'));
      await tester.pumpAndSettle();
      expect(taps, 1);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('card')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      // The raised copy is on top; the hidden original keeps its place.
      expect(find.text('card'), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.text('Pin')).dy,
        lessThan(tester.getTopLeft(find.text('Delete')).dy),
      );
      await gesture.moveTo(tester.getCenter(find.text('Pin')));
      await tester.pumpAndSettle();
      expect(_highlight(tester).row, isNotNull);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(ran, ['pin']);
      expect(taps, 1);
      expect(find.text('card'), findsOneWidget);
    });

    testWidgets('context menu: release in place keeps it open', (tester) async {
      final ran = <String>[];
      await tester.pumpWidget(
        _app(
          McContextMenu(
            actions: [
              McContextMenuAction(label: 'Pin', onPressed: () => ran.add('p')),
            ],
            child: const SizedBox(width: 160, height: 80, child: Text('card')),
          ),
        ),
      );
      await tester.longPress(find.text('card'));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsNothing);
      expect(ran, isEmpty);

      await tester.longPress(find.text('card'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pin'));
      await tester.pumpAndSettle();
      expect(ran, ['p']);
    });

    testWidgets('context menu closes when its action pushes a page', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: Scaffold(
            body: McContextMenu(
              actions: [
                McContextMenuAction(
                  label: 'Open',
                  onPressed: () => navigator.currentState!.push<void>(
                    MaterialPageRoute(
                      builder: (_) => const Scaffold(body: Text('page')),
                    ),
                  ),
                ),
              ],
              child: const SizedBox(
                width: 160,
                height: 80,
                child: Text('card'),
              ),
            ),
          ),
        ),
      );
      await tester.longPress(find.text('card'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('page'), findsOneWidget);
      expect(find.text('Open'), findsNothing);

      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('card').hitTestable(), findsOneWidget);
    });

    testWidgets('context menu closes when a page covers an outer navigator', (
      tester,
    ) async {
      final root = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: root,
          home: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                body: McContextMenu(
                  actions: [
                    McContextMenuAction(label: 'Pin', onPressed: () {}),
                  ],
                  child: const SizedBox(
                    width: 160,
                    height: 80,
                    child: Text('card'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.longPress(find.text('card'));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);

      root.currentState!.push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold(body: Text('page'))),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Pin'), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the panel shrinks back after touching a disabled row', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_menu((_) {})));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      double width() => tester.getBottomRight(find.byType(McGlass)).dx;
      final rest = width();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Off')),
      );
      await tester.pumpAndSettle();
      expect(width(), greaterThan(rest + 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(width(), closeTo(rest, 0.5));
    });

    testWidgets('context menu hides the page from screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              TextButton(onPressed: () {}, child: const Text('behind')),
              McContextMenu(
                actions: [McContextMenuAction(label: 'Pin', onPressed: () {})],
                child: const SizedBox(
                  width: 160,
                  height: 80,
                  child: Text('card'),
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.semantics.byLabel('behind'), findsOneWidget);
      await tester.longPress(find.text('card'));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('behind'), findsNothing);
      expect(find.semantics.byLabel('Pin'), findsOneWidget);
      expect(find.semantics.byLabel('Dismiss'), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('behind'), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('without Liquid Glass rows highlight themselves', (tester) async {
    McGlassTheme.debugLiquidSupportedOverride = false;
    await tester.pumpWidget(_app(_menu((_) {})));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(McMenuHighlight), findsNothing);

    Color? fill() =>
        (tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.text('B'),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as ShapeDecoration)
            .color;
    expect(fill()!.a, 0);
    final gesture = await tester.startGesture(tester.getCenter(find.text('A')));
    await gesture.moveTo(tester.getCenter(find.text('B')));
    await tester.pump();
    expect(fill()!.a, greaterThan(0));
    await gesture.cancel();
    await tester.pumpAndSettle();
  });
}

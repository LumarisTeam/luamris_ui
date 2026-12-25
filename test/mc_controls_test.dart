import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(McGlassStyle style, Widget child) => MaterialApp(
  theme: McThemeData.materialTheme(McColors.light),
  builder: (context, page) => McGlassTheme(style: style, child: page!),
  home: Scaffold(
    body: Center(child: SizedBox(width: 300, child: child)),
  ),
);

/// Leaves the list out of range when it shrinks, so it settles by itself.
class _SettlingPhysics extends ClampingScrollPhysics {
  const _SettlingPhysics({super.parent});

  @override
  _SettlingPhysics applyTo(ScrollPhysics? ancestor) =>
      _SettlingPhysics(parent: buildParent(ancestor));

  @override
  double adjustPositionForNewDimensions({
    required ScrollMetrics oldPosition,
    required ScrollMetrics newPosition,
    required bool isScrolling,
    required double velocity,
  }) => newPosition.pixels;
}

void main() {
  setUp(() => McGlassTheme.debugLiquidSupportedOverride = true);
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final style in McGlassStyle.values) {
    group('$style', () {
      testWidgets('expanded button fills the width and centers its label', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            style,
            McButton.primary(
              expand: true,
              icon: const Icon(CupertinoIcons.globe),
              onPressed: () {},
              child: const Text('Go'),
            ),
          ),
        );
        final button = tester.getRect(find.byType(McButton));
        final icon = tester.getRect(find.byIcon(CupertinoIcons.globe));
        final label = tester.getRect(find.text('Go'));
        expect(button.width, 300);
        expect(
          (icon.left + label.right) / 2,
          moreOrLessEquals(button.center.dx, epsilon: 0.5),
        );
      });

      testWidgets('loading button shows a spinner and ignores taps', (
        tester,
      ) async {
        var taps = 0;
        await tester.pumpWidget(
          _app(
            style,
            McButton.primary(
              loading: true,
              icon: const Icon(CupertinoIcons.globe),
              onPressed: () => taps++,
              child: const Text('Go'),
            ),
          ),
        );
        await tester.tap(find.text('Go'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(taps, 0);
        expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
        expect(find.byIcon(CupertinoIcons.globe), findsNothing);
      });

      testWidgets('card radius', (tester) async {
        late double radius;
        await tester.pumpWidget(
          _app(
            style,
            Builder(
              builder: (context) {
                radius = McGlassTheme.cardRadiusOf(context);
                return const SizedBox();
              },
            ),
          ),
        );
        expect(
          radius,
          style == McGlassStyle.liquid ? McRadii.liquidCard : McRadii.card,
        );
      });

      testWidgets('slider reports drags', (tester) async {
        var value = 0.5;
        await tester.pumpWidget(
          _app(
            style,
            StatefulBuilder(
              builder: (context, setState) => McSlider(
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        );
        expect(
          find.byType(GlassSlider),
          style == McGlassStyle.liquid ? findsOneWidget : findsNothing,
        );
        await tester.drag(find.byType(McSlider), const Offset(80, 0));
        await tester.pumpAndSettle();
        expect(value, greaterThan(0.6));

        await tester.tapAt(
          tester.getTopLeft(find.byType(McSlider)) +
              Offset(75, tester.getSize(find.byType(McSlider)).height / 2),
        );
        await tester.pumpAndSettle();
        expect(value, closeTo(0.22, 0.05));
      });

      testWidgets('search field edits and clears', (tester) async {
        final values = <String>[];
        await tester.pumpWidget(
          _app(style, McSearchField(onChanged: values.add)),
        );
        await tester.enterText(find.byType(EditableText), 'abc');
        await tester.pump();
        await tester.tap(find.byIcon(CupertinoIcons.xmark_circle_fill));
        await tester.pump();
        expect(values, ['abc', '']);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('checkbox toggles, exposes its state and can be disabled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var value = false;
    await tester.pumpWidget(
      _app(
        McGlassStyle.liquid,
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              McCheckbox(
                value: value,
                semanticLabel: 'agree',
                onChanged: (next) => setState(() => value = next),
              ),
              const McCheckbox(
                value: false,
                semanticLabel: 'locked',
                onChanged: null,
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(McCheckbox).first), const Size(44, 44));
    await tester.tap(find.byType(McCheckbox).first);
    await tester.pumpAndSettle();
    expect(value, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(value, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(
      tester.getSemantics(find.bySemanticsLabel('agree')),
      isSemantics(isChecked: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('locked')),
      isSemantics(isChecked: false, hasTapAction: false),
    );
    handle.dispose();
  });

  testWidgets('scroll edge follows the content under it', (tester) async {
    var rows = 60;
    late StateSetter setRows;
    await tester.pumpWidget(
      _app(
        McGlassStyle.liquid,
        Stack(
          children: [
            // Page transitions put a translation above the list.
            FractionalTranslation(
              translation: Offset.zero,
              child: StatefulBuilder(
                builder: (context, setState) {
                  setRows = setState;
                  return ListView(
                    physics: const _SettlingPhysics(),
                    children: [
                      for (var i = 0; i < rows; i++)
                        SizedBox(height: 40, child: Text('$i')),
                    ],
                  );
                },
              ),
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 60,
              child: McScrollEdge(),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProgressiveBlur), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressiveBlur), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressiveBlur), findsNothing);

    // Removing rows while scrolled starts a settle animation during layout.
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressiveBlur), findsOneWidget);
    setRows(() => rows = 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ProgressiveBlur), findsNothing);
  });

  testWidgets('scroll edge knows the scroll state after a style change', (
    tester,
  ) async {
    Widget page(McGlassStyle style) => _app(
      style,
      Stack(
        children: [
          ListView(children: const [SizedBox(height: 3000)]),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 60,
            child: McScrollEdge(fallback: Text('frosted')),
          ),
        ],
      ),
    );
    await tester.pumpWidget(page(McGlassStyle.frosted));
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('frosted'), findsOneWidget);
    await tester.pumpWidget(page(McGlassStyle.liquid));
    await tester.pumpAndSettle();
    expect(find.text('frosted'), findsNothing);
    expect(find.byType(ProgressiveBlur), findsOneWidget);
  });

  testWidgets('liquid slider snaps taps to divisions and follows RTL', (
    tester,
  ) async {
    final values = <double>[];
    final ends = <double>[];
    await tester.pumpWidget(
      _app(
        McGlassStyle.liquid,
        Directionality(
          textDirection: TextDirection.rtl,
          child: McSlider(
            value: 10,
            min: 0,
            max: 10,
            divisions: 5,
            onChanged: values.add,
            onChangeEnd: ends.add,
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(McSlider));
    await tester.tapAt(Offset(rect.right - 80, rect.center.dy));
    await tester.pumpAndSettle();
    expect(values, [2.0]);
    expect(ends, [2.0]);
  });
}

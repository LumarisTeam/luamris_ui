import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:luamris_ui/src/widgets/mc_section_rows.dart';
import 'package:material_ui/material_ui.dart';

const _items = [
  McPopoverMenuItem(value: 'a', label: '选项 A'),
  McPopoverMenuItem(value: 'b', label: '选项 B'),
  McPopoverMenuItem(value: 'c', label: '选项 C'),
];

Widget _app(
  Widget child, {
  bool cupertino = false,
  bool reduceMotion = false,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) {
  Widget builder(BuildContext context, Widget? page) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: reduceMotion,
      textScaler: TextScaler.linear(scale),
    ),
    child: McThemeData.wrap(
      child: Directionality(textDirection: direction, child: page!),
    ),
  );
  final body = Align(alignment: Alignment.topCenter, child: child);
  return cupertino
      ? CupertinoApp(
          theme: CupertinoThemeData(brightness: brightness),
          builder: builder,
          home: CupertinoPageScaffold(child: body),
        )
      : MaterialApp(
          theme: McThemeData.materialTheme(
            brightness == Brightness.dark ? McColors.dark : McColors.light,
          ),
          builder: builder,
          home: Scaffold(body: body),
        );
}

McMenuTile<String> _tile({
  String title = '学期',
  Widget? leading,
  List<McPopoverMenuItem<String>> items = _items,
  String? selected,
  ValueChanged<String>? onSelected,
  bool enabled = true,
  bool loading = false,
}) => McMenuTile<String>(
  title: Text(title),
  leading: leading,
  items: items,
  selectedValue: selected,
  onSelected: onSelected ?? (_) {},
  placeholder: '请选择',
  enabled: enabled,
  loading: loading,
);

Color? _fill(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(McMenuTile<String>),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return (container.decoration! as ShapeDecoration).color;
}

void main() {
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final liquid in [true, false]) {
    for (final cupertino in [true, false]) {
      testWidgets('picks a value, liquid: $liquid, cupertino: $cupertino', (
        tester,
      ) async {
        McGlassTheme.debugLiquidSupportedOverride = liquid;
        String? value;
        await tester.pumpWidget(
          _app(
            cupertino: cupertino,
            StatefulBuilder(
              builder: (context, setState) => McSection(
                children: [
                  _tile(
                    selected: value,
                    onSelected: (v) => setState(() => value = v),
                  ),
                ],
              ),
            ),
          ),
        );
        final colors = tester.element(find.text('请选择')).mc;
        expect(
          tester.widget<Text>(find.text('请选择')).style!.color,
          colors.tertiaryLabel,
        );
        await tester.tap(find.text('学期'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('选项 B'));
        await tester.pumpAndSettle();
        expect(value, 'b');
        expect(find.text('请选择'), findsNothing);
        expect(
          tester.widget<Text>(find.text('选项 B')).style!.color,
          colors.secondaryLabel,
        );

        await tester.tap(find.text('学期'));
        await tester.pumpAndSettle();
        final check = tester.getCenter(find.byIcon(CupertinoIcons.checkmark));
        expect(
          check.dy,
          closeTo(tester.getCenter(find.text('选项 B').last).dy, 2),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('hold, slide onto a row and release selects it', (tester) async {
    final selected = <String>[];
    await tester.pumpWidget(_app(_tile(onSelected: selected.add)));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('学期')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await gesture.moveTo(tester.getCenter(find.text('选项 C')));
    await tester.pump();
    expect(selected, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selected, ['c']);
  });

  testWidgets('sliding inside the open menu selects on release', (
    tester,
  ) async {
    final selected = <String>[];
    await tester.pumpWidget(_app(_tile(onSelected: selected.add)));
    await tester.tap(find.text('学期'));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('选项 A')),
    );
    await gesture.moveTo(tester.getCenter(find.text('选项 B')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selected, ['b']);
  });

  testWidgets('highlights while pressed and not while scrolling', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(ListView(children: [_tile(), const SizedBox(height: 2000)])),
    );
    final fill = tester.element(find.text('学期')).mc.selectionFill;
    expect(_fill(tester)!.a, 0);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('学期')),
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(_fill(tester), fill);
    await gesture.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(_fill(tester)!.a, 0);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsNothing);

    final tap = await tester.startGesture(tester.getCenter(find.text('学期')));
    await tester.pump(const Duration(milliseconds: 150));
    await tap.up();
    await tester.pumpAndSettle();
    expect(_fill(tester)!.a, 0);
    expect(find.text('选项 A'), findsOneWidget);
  });

  testWidgets('hover shows and clears', (tester) async {
    await tester.pumpWidget(_app(_tile()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 500));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('学期')));
    await tester.pumpAndSettle();
    expect(_fill(tester), tester.element(find.text('学期')).mc.cardOverlay);
    await mouse.moveTo(const Offset(400, 500));
    await tester.pumpAndSettle();
    expect(_fill(tester)!.a, 0);
  });

  testWidgets('a press that ends in loading leaves no highlight behind', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_tile()));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('学期')),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpWidget(_app(_tile(loading: true)));
    await gesture.up();
    await tester.pumpWidget(_app(_tile()));
    expect(_fill(tester)!.a, 0);
  });

  testWidgets('one tab stop opens the menu from the keyboard', (tester) async {
    final selected = <String>[];
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _tile(onSelected: selected.add),
            McButton.primary(onPressed: () {}, child: const Text('next')),
          ],
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, ['b']);
    expect(find.text('选项 A'), findsNothing);

    // Focus is back on the row, and the next stop is the button.
    final row = FocusManager.instance.primaryFocus!;
    expect(
      find.descendant(
        of: find.byType(McMenuTile<String>),
        matching: find.byElementPredicate((e) => e == row.context),
      ),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(McButton),
        matching: find.byElementPredicate(
          (e) => e == FocusManager.instance.primaryFocus!.context,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('is one button with title and value that opens the menu', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        McSection(
          header: const Text('设置'),
          children: [
            _tile(selected: 'a', leading: const Icon(CupertinoIcons.book)),
          ],
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(McMenuTile<String>));
    expect(
      node,
      isSemantics(
        label: '学期',
        value: '选项 A',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    expect(node.mergeAllDescendantsIntoThisNode, isTrue);
    expect(node.childrenCount, 0);
    tester.semantics.tap(find.semantics.byLabel('学期'));
    await tester.pumpAndSettle();
    expect(find.text('选项 B'), findsOneWidget);
    handle.dispose();
  });

  for (final (name, tile) in [
    ('loading', _tile(loading: true)),
    ('disabled', _tile(enabled: false)),
    ('empty', _tile(items: const [])),
  ]) {
    testWidgets('$name does not open', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(tile));
      expect(
        find.byType(CupertinoActivityIndicator),
        name == 'loading' ? findsOneWidget : findsNothing,
      );
      expect(
        find.byIcon(CupertinoIcons.chevron_up_chevron_down),
        name == 'loading' ? findsNothing : findsOneWidget,
      );
      expect(
        tester.getSemantics(find.byType(McMenuTile<String>)),
        isSemantics(
          label: '学期',
          value: '请选择',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      await tester.tap(find.text('学期'));
      await tester.longPress(find.text('学期'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('选项 A'), findsNothing);
      handle.dispose();
    });
  }

  for (final direction in TextDirection.values) {
    for (final form in [true, false]) {
      testWidgets('separator and menu line up, $direction, form: $form', (
        tester,
      ) async {
        final children = [
          _tile(leading: const Icon(CupertinoIcons.book)),
          const McListTile(title: Text('下一行')),
        ];
        await tester.pumpWidget(
          _app(
            direction: direction,
            form
                ? McFormSection(children: children)
                : McSection(children: children),
          ),
        );
        final rtl = direction == TextDirection.rtl;
        final rows = tester.renderObject<RenderMcSectionRows>(
          find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_SectionRows',
          ),
        );
        final origin = rows.localToGlobal(Offset.zero);
        final separator = rows.separators.single.shift(origin);
        final title = tester.getRect(find.text('学期'));
        if (rtl) {
          expect(separator.right, closeTo(title.right, 0.1));
        } else {
          expect(separator.left, closeTo(title.left, 0.1));
        }

        final row = tester.getRect(find.byType(McMenuTile<String>));
        await tester.tap(find.text('学期'));
        await tester.pumpAndSettle();
        final option = tester.getRect(
          find.ancestor(of: find.text('选项 A'), matching: find.byType(McGlass)),
        );
        // On the side of the chevron, inside the screen margin.
        if (rtl) {
          expect(option.left - row.left, inInclusiveRange(0, 9));
        } else {
          expect(row.right - option.right, inInclusiveRange(0, 9));
        }
      });
    }
  }

  const long = '一个非常非常长的选项名称，窄屏幕一行放不下，必须省略';
  for (final direction in TextDirection.values) {
    for (final brightness in Brightness.values) {
      testWidgets('fits 320pt at scale 2, $direction, $brightness', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          _app(
            scale: 2,
            reduceMotion: true,
            direction: direction,
            brightness: brightness,
            SingleChildScrollView(
              child: McSection(
                margin: const EdgeInsets.all(16),
                children: [
                  _tile(
                    title: '也很长的行标题文字',
                    leading: const Icon(CupertinoIcons.book),
                    items: const [McPopoverMenuItem(value: 'x', label: long)],
                    selected: 'x',
                  ),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final value = tester.getRect(find.text(long));
        final title = tester.getRect(find.text('也很长的行标题文字'));
        expect(value.overlaps(title), isFalse);
        expect(title.width, greaterThan(50));
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.descendant(
                  of: find.text(long),
                  matching: find.byType(RichText),
                ),
              )
              .didExceedMaxLines,
          isTrue,
        );
        await tester.tap(find.text('也很长的行标题文字'));
        await tester.pump();
        expect(find.text(long), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a short title leaves its room to the value, in a dialog too', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        AlertDialog(
          content: SizedBox(
            width: 260,
            child: IntrinsicHeight(
              child: _tile(
                title: '校',
                items: const [
                  McPopoverMenuItem(value: 'x', label: '十个字长的校区名称'),
                ],
                selected: 'x',
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // More than half of the row.
    expect(tester.getSize(find.text('十个字长的校区名称')).width, 9 * 16);
    expect(
      tester.getSize(find.byType(McMenuTile<String>)).height,
      greaterThanOrEqualTo(44),
    );
  });
}

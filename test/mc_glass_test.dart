import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({
  required WidgetBuilder home,
  McGlassStyle? style,
  McColors colors = McColors.light,
}) => MaterialApp(
  theme: McThemeData.materialTheme(colors),
  builder: (context, child) =>
      style == null ? child! : McGlassTheme(style: style, child: child!),
  home: Scaffold(body: Builder(builder: home)),
);

void main() {
  setUp(() => McGlassTheme.debugLiquidSupportedOverride = null);
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  test('liquid glass requires iOS 26, shaders and normal contrast', () {
    bool supported(
      String version, {
      bool shaders = true,
      bool highContrast = false,
    }) => McGlassTheme.meetsRequirements(
      iosVersion: version,
      shaderSupported: shaders,
      highContrast: highContrast,
    );
    const ios26 = 'Version 26.0 (Build 23A341)';

    expect(supported(ios26), isTrue);
    expect(supported('Version 27.2 (Build 24B8117)'), isTrue);
    expect(supported('Version 18.7.2 (Build 22H124)'), isFalse);
    expect(supported(''), isFalse);
    expect(supported(ios26, shaders: false), isFalse);
    expect(supported(ios26, highContrast: true), isFalse);
  });

  for (final (style, supported, liquid) in const [
    (null, true, true),
    (null, false, false),
    (McGlassStyle.liquid, true, true),
    (McGlassStyle.liquid, false, false),
    (McGlassStyle.frosted, true, false),
  ]) {
    testWidgets('style $style on supported=$supported renders liquid=$liquid', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = supported;
      await tester.pumpWidget(
        _app(
          style: style,
          home: (_) => const McCard.glass(child: Text('A')),
        ),
      );
      expect(
        find.byType(AdaptiveGlass),
        liquid ? findsOneWidget : findsNothing,
      );
      expect(find.text('A'), findsOneWidget);
    });
  }

  for (final style in McGlassStyle.values) {
    testWidgets('menu, dialog and toast follow the $style theme', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      final glass = style == McGlassStyle.liquid
          ? findsOneWidget
          : findsNothing;
      late BuildContext page;
      await tester.pumpWidget(
        _app(
          style: style,
          home: (context) {
            page = context;
            return Center(
              child: McPopoverMenu<int>(
                items: const [McPopoverMenuItem(value: 1, label: '选项')],
                onSelected: (_) {},
                child: const Text('菜单'),
              ),
            );
          },
        ),
      );

      await tester.tap(find.text('菜单'));
      await tester.pumpAndSettle();
      expect(find.byType(AdaptiveGlass), glass);
      await tester.tap(find.text('选项'));
      await tester.pumpAndSettle();
      expect(find.byType(AdaptiveGlass), findsNothing);

      showMcConfirmDialog(
        context: page,
        title: '标题',
        message: '内容',
        cancelText: '取消',
        confirmText: '好',
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdaptiveGlass), glass);
      await tester.tap(find.text('好'));
      await tester.pumpAndSettle();
      expect(find.byType(AdaptiveGlass), findsNothing);

      McFeedback.showInfo(page, message: '提示');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(AdaptiveGlass), glass);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  for (final style in McGlassStyle.values) {
    testWidgets('$style dialog stays open when its padding is tapped', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      late BuildContext page;
      await tester.pumpWidget(
        _app(
          style: style,
          home: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      );
      showMcConfirmDialog(
        context: page,
        title: '标题',
        message: '内容',
        cancelText: '取消',
        confirmText: '好',
      );
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.byType(McGlass));

      await tester.tapAt(panel.topCenter + const Offset(0, 8));
      await tester.pumpAndSettle();
      expect(find.text('标题'), findsOneWidget);

      await tester.tapAt(panel.topCenter - const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(find.text('标题'), findsNothing);
    });
  }

  testWidgets('liquid glass never fades under a partial opacity', (
    tester,
  ) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    late BuildContext page;
    await tester.pumpWidget(
      _app(
        home: (context) {
          page = context;
          return McCard.glass(onPressed: () {}, child: const Text('卡片'));
        },
      ),
    );

    void expectOpaqueAncestors(Finder glass) {
      expect(glass, findsOneWidget);
      for (final fade in tester.widgetList<FadeTransition>(
        find.ancestor(of: glass, matching: find.byType(FadeTransition)),
      )) {
        expect(fade.opacity.value, 1);
      }
      for (final fade in tester.widgetList<AnimatedOpacity>(
        find.ancestor(of: glass, matching: find.byType(AnimatedOpacity)),
      )) {
        expect(fade.opacity, 1);
      }
    }

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('卡片')),
    );
    await tester.pump(const Duration(milliseconds: 120));
    expectOpaqueAncestors(find.byType(McGlass));
    await gesture.up();
    await tester.pumpAndSettle();

    showMcConfirmDialog(
      context: page,
      title: '标题',
      message: '内容',
      cancelText: '取消',
      confirmText: '好',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expectOpaqueAncestors(
      find.ancestor(of: find.text('标题'), matching: find.byType(McGlass)),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('child state survives a style change', (tester) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    Widget build(McGlassStyle style) => _app(
      style: style,
      home: (_) => const McCard.glass(child: TextField()),
    );
    await tester.pumpWidget(build(McGlassStyle.liquid));
    await tester.enterText(find.byType(TextField), '已输入');
    await tester.pumpWidget(build(McGlassStyle.frosted));
    expect(find.byType(AdaptiveGlass), findsNothing);
    expect(find.text('已输入'), findsOneWidget);
  });

  testWidgets('glass brightness follows the app theme, not the system', (
    tester,
  ) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      _app(home: (_) => const McCard.glass(child: Text('A'))),
    );
    expect(
      GlassTheme.brightnessOf(tester.element(find.byType(AdaptiveGlass))),
      Brightness.light,
    );
  });

  group('jelly motion', () {
    double widthOf(WidgetTester tester, Finder finder) {
      final box = tester.renderObject<RenderBox>(finder);
      return box.localToGlobal(box.size.topRight(Offset.zero)).dx -
          box.localToGlobal(Offset.zero).dx;
    }

    Future<void> pumpButton(WidgetTester tester, McGlassStyle style) =>
        tester.pumpWidget(
          _app(
            style: style,
            home: (_) => Center(
              child: McButton.primary(
                onPressed: () {},
                child: const Text('保存'),
              ),
            ),
          ),
        );

    testWidgets('a pressed button swells, then undershoots and rests', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      await pumpButton(tester, McGlassStyle.liquid);
      final label = find.text('保存');
      final rest = widthOf(tester, label);

      final gesture = await tester.startGesture(tester.getCenter(label));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(widthOf(tester, label), greaterThan(rest * 1.05));

      await gesture.up();
      var narrowest = double.infinity;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        narrowest = math.min(narrowest, widthOf(tester, label));
      }
      expect(narrowest, lessThan(rest * 0.995));
      await tester.pumpAndSettle();
      expect(widthOf(tester, label), closeTo(rest, 0.01));
    });

    testWidgets('frosted and reduced motion keep the button still', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      for (final (style, reduceMotion) in const [
        (McGlassStyle.frosted, false),
        (McGlassStyle.liquid, true),
      ]) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(reduceMotion: reduceMotion);
        await tester.pumpWidget(const SizedBox());
        await pumpButton(tester, style);
        final label = find.text('保存');
        final rest = widthOf(tester, label);
        final gesture = await tester.startGesture(tester.getCenter(label));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(widthOf(tester, label), rest, reason: '$style');
        await gesture.up();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a button stops swelling once the list scrolls', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      await tester.pumpWidget(
        _app(
          home: (_) => ListView(
            children: [
              McButton.primary(onPressed: () {}, child: const Text('保存')),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      final label = find.text('保存');
      final rest = widthOf(tester, label);
      final gesture = await tester.startGesture(tester.getCenter(label));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(widthOf(tester, label), closeTo(rest, 0.05));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a dialog grows past its size before it settles', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      late BuildContext page;
      await tester.pumpWidget(
        _app(
          home: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      );
      showMcConfirmDialog(context: page, message: '内容');
      await tester.pump();
      final panel = find.byType(McGlass);
      final widths = <double>[];
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        widths.add(widthOf(tester, panel));
      }
      await tester.pumpAndSettle();
      final rest = widthOf(tester, panel);
      expect(widths.first, lessThan(rest * 0.9));
      expect(widths.reduce(math.max), greaterThan(rest * 1.01));
    });
  });

  for (final colors in [McColors.light, McColors.dark]) {
    testWidgets('dialog cancel stands out from ${colors.brightness} glass', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      late BuildContext page;
      await tester.pumpWidget(
        _app(
          colors: colors,
          home: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      );
      showMcConfirmDialog(context: page, message: '内容', cancelText: '取消');
      await tester.pumpAndSettle();
      final fill =
          tester
                  .widget<Container>(
                    find
                        .ancestor(
                          of: find.text('取消'),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as ShapeDecoration;
      final panel = colors.background;
      final button = Color.alphaBlend(fill.color!, panel);
      final light = math.max(
        panel.computeLuminance(),
        button.computeLuminance(),
      );
      final dark = math.min(
        panel.computeLuminance(),
        button.computeLuminance(),
      );
      expect((light + 0.05) / (dark + 0.05), greaterThan(1.3));
    });
  }

  for (final style in McGlassStyle.values) {
    testWidgets('$style sheet, action sheet and controls work', (tester) async {
      McGlassTheme.debugLiquidSupportedOverride = true;
      final liquid = style == McGlassStyle.liquid;
      late BuildContext page;
      var on = false;
      var segment = 0;
      await tester.pumpWidget(
        _app(
          style: style,
          home: (_) => StatefulBuilder(
            builder: (context, setState) {
              page = context;
              return Column(
                children: [
                  McSwitch(
                    value: on,
                    onChanged: (value) => setState(() => on = value),
                  ),
                  McSegmentedControl<int>(
                    groupValue: segment,
                    onValueChanged: (value) =>
                        setState(() => segment = value ?? 0),
                    children: const {0: Text('甲'), 1: Text('乙')},
                  ),
                ],
              );
            },
          ),
        ),
      );
      await tester.tap(find.byType(McSwitch));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      final control = tester.getRect(find.byType(McSegmentedControl<int>));
      await tester.tapAt(control.center + Offset(liquid ? 150 : 12, 0));
      await tester.pumpAndSettle();
      expect(segment, 1);

      showMcBottomSheet<void>(
        context: page,
        detents: const [0.4, 0.8],
        initialDetentIndex: 1,
        showCloseButton: true,
        builder: (_) => const Text('弹层'),
      );
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.text('弹层'),
          matching: find.byType(AdaptiveGlass),
        ),
        liquid ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('弹层'), findsNothing);

      final result = showCupertinoModalPopup<int>(
        context: page,
        builder: (context) => McGlassTheme(
          style: style,
          child: McActionSheet(
            title: const Text('外观'),
            actions: [
              McActionSheetAction(
                onPressed: () => Navigator.of(context).pop(7),
                child: const Text('浅色'),
              ),
            ],
            cancelButton: McActionSheetAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(CupertinoActionSheet),
        liquid ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.text('浅色'));
      await tester.pumpAndSettle();
      expect(await result, 7);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('overlays keep the style of the page that opened them', (
    tester,
  ) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    late BuildContext page;
    await tester.pumpWidget(
      MaterialApp(
        home: McGlassTheme(
          style: McGlassStyle.frosted,
          child: Builder(
            builder: (context) {
              page = context;
              return const Scaffold();
            },
          ),
        ),
      ),
    );
    showMcConfirmDialog(context: page, message: '内容');
    McFeedback.showInfo(page, message: '提示');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(McGlass), findsNWidgets(2));
    expect(find.byType(AdaptiveGlass), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('glass inside glass becomes a plain fill', (tester) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    await tester.pumpWidget(
      _app(
        home: (_) => const McCard.glass(child: McCard.glass(child: Text('A'))),
      ),
    );
    expect(find.byType(McGlass), findsNWidgets(2));
    expect(find.byType(AdaptiveGlass), findsOneWidget);
  });

  group('regressions', () {
    setUp(() => McGlassTheme.debugLiquidSupportedOverride = true);

    testWidgets('turning on Reduce Motion does not swallow the next tap', (
      tester,
    ) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      var taps = 0;
      await tester.pumpWidget(
        _app(
          home: (_) => Center(
            child: McButton.primary(
              onPressed: () => taps++,
              child: const Text('保存'),
            ),
          ),
        ),
      );
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('保存')),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('a button can disappear under the finger', (tester) async {
      Widget build(bool shown) => _app(
        home: (_) => shown
            ? McButton.primary(onPressed: () {}, child: const Text('保存'))
            : const SizedBox(),
      );
      await tester.pumpWidget(build(true));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('保存')),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(build(false));
      await gesture.moveBy(const Offset(4, 4));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a pressed McAnimatedButton can be removed', (tester) async {
      Widget build(bool shown) => _app(
        home: (_) => shown
            ? McAnimatedButton(onTap: () {}, child: const Text('卡片'))
            : const SizedBox(),
      );
      await tester.pumpWidget(build(true));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('卡片')),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpWidget(build(false));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('segmented control fits unbounded width and wrapped labels', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          home: (_) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: McSegmentedControl<int>(
              groupValue: 0,
              onValueChanged: (_) {},
              children: const {
                0: Padding(padding: EdgeInsets.all(4), child: Text('全部')),
                1: Center(child: Text('本科')),
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('全部'), findsOneWidget);
      expect(find.bySemanticsLabel('本科'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a rejected switch drag goes back', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        _app(
          home: (_) => Center(
            child: RepaintBoundary(
              child: McSwitch(value: false, onChanged: changes.add),
            ),
          ),
        ),
      );
      Future<List<int>> pixels() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find
              .ancestor(
                of: find.byType(McSwitch),
                matching: find.byType(RepaintBoundary),
              )
              .first,
        );
        return (await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = await image.toByteData();
          image.dispose();
          return data!.buffer.asUint8List();
        }))!;
      }

      await tester.pumpAndSettle();
      final off = await pixels();
      await tester.drag(find.byType(McSwitch), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(changes, [true]);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(await pixels(), off);
    });

    for (final (size, scale) in const [
      (Size(375, 667), 1.0),
      (Size(844, 390), 2.0),
    ]) {
      testWidgets('long action sheet and dialog fit $size at $scale', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        late BuildContext page;
        await tester.pumpWidget(
          MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            child: _app(
              home: (context) {
                page = context;
                return const SizedBox();
              },
            ),
          ),
        );
        showCupertinoModalPopup<void>(
          context: page,
          builder: (context) => McActionSheet(
            title: const Text('语言'),
            message: Text('说明文字' * 40),
            actions: [
              for (var i = 0; i < 10; i++)
                McActionSheetAction(onPressed: () {}, child: Text('选项 $i')),
            ],
            cancelButton: McActionSheetAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('取消'));
        await tester.pumpAndSettle();
        expect(find.byType(McActionSheet), findsNothing);

        final result = showMcConfirmDialog(
          context: page,
          title: '提示',
          message: '导入说明' * 300,
          confirmText: '好',
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('好'));
        await tester.pumpAndSettle();
        expect(await result, isTrue);
      });
    }

    testWidgets('showMcSheet keeps the style of the page', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1024, 1366);
      addTearDown(tester.view.reset);
      late BuildContext page;
      await tester.pumpWidget(
        MaterialApp(
          home: McGlassTheme(
            style: McGlassStyle.frosted,
            child: Builder(
              builder: (context) {
                page = context;
                return const Scaffold();
              },
            ),
          ),
        ),
      );
      showMcSheet<void>(context: page, builder: (_) => const Text('表单'));
      await tester.pumpAndSettle();
      expect(find.byType(McGlass), findsOneWidget);
      expect(find.byType(AdaptiveGlass), findsNothing);
    });
  });
}

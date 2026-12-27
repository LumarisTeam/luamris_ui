import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget _bar({
  required ValueChanged<int> onItemSelected,
  int selectedIndex = 0,
  McGlassStyle style = McGlassStyle.frosted,
  McColors colors = McColors.light,
  List<String> labels = const ['首页', '课表', '成绩', '我的'],
  double textScale = 1,
  Widget? body,
  TextDirection textDirection = TextDirection.ltr,
  List<String?> badges = const [null, null, null, null],
  List<String?> badgeLabels = const [null, null, null, null],
}) => MaterialApp(
  theme: McThemeData.materialTheme(colors),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: Directionality(
      textDirection: textDirection,
      child: McGlassTheme(style: style, child: child!),
    ),
  ),
  home: Scaffold(
    extendBody: true,
    body: body,
    bottomNavigationBar: McBottomBar(
      items: [
        for (final (index, label) in labels.indexed)
          McBottomBarItem(
            icon: const Icon(CupertinoIcons.book),
            selectedIcon: const Icon(CupertinoIcons.book_fill),
            label: label,
            badge: badges.elementAtOrNull(index),
            badgeSemanticLabel: badgeLabels.elementAtOrNull(index),
          ),
      ],
      selectedIndex: selectedIndex,
      onItemSelected: onItemSelected,
    ),
  ),
);

void _phone(WidgetTester tester, {double width = 393, double bottom = 34}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 852);
  tester.view.padding = FakeViewPadding(bottom: bottom);
  tester.view.viewPadding = FakeViewPadding(bottom: bottom);
  addTearDown(tester.view.reset);
}

/// Equal up to rounding of one step per channel.
Matcher _near(Color color) => predicate<int>((value) {
  final other = Color(value), want = color.toARGB32();
  return [0, 8, 16, 24].every(
    (shift) =>
        (((other.toARGB32() >> shift) & 0xFF) - ((want >> shift) & 0xFF))
            .abs() <=
        1,
  );
}, 'is close to $color');

void main() {
  setUp(() => McGlassTheme.debugLiquidSupportedOverride = true);
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final style in McGlassStyle.values) {
    for (final scale in [1.0, 1.5, 3.0]) {
      testWidgets('$style reports taps and semantics at text scale $scale', (
        tester,
      ) async {
        _phone(tester, width: 320);
        final handle = tester.ensureSemantics();
        final taps = <int>[];
        await tester.pumpWidget(
          _bar(style: style, textScale: scale, onItemSelected: taps.add),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        for (final label in ['首页', '课表', '成绩', '我的']) {
          expect(find.bySemanticsLabel(label), findsOneWidget);
        }
        expect(
          tester.getSemantics(find.bySemanticsLabel('首页')),
          isSemantics(isButton: true, isSelected: true, hasTapAction: true),
        );

        final y = tester.getCenter(find.byType(McBottomBar)).dy;
        await tester.tapAt(Offset(320 - 21 - 30, y));
        await tester.pumpAndSettle();
        // Selected item again: hosts use it to return to the root page.
        await tester.tapAt(Offset(21 + 30, y));
        await tester.pumpAndSettle();
        expect(taps, [3, 0]);
        handle.dispose();
      });
    }
  }

  for (final inset in const [0.0, 24.0, 34.0, 48.0]) {
    testWidgets('frosted bar fills the bottom edge with a $inset inset', (
      tester,
    ) async {
      _phone(tester, bottom: inset);
      await tester.pumpWidget(_bar(onItemSelected: (_) {}));
      expect(
        tester.getRect(find.byType(McGlass)),
        Rect.fromLTRB(0, 852 - inset - 64, 393, 852),
      );
    });
  }

  for (final (inset, margin) in const [
    (0.0, 20.0),
    (24.0, 20.0),
    (34.0, 20.0),
    (48.0, 56.0),
  ]) {
    testWidgets('liquid capsule floats $margin above a $inset inset', (
      tester,
    ) async {
      _phone(tester, bottom: inset);
      await tester.pumpWidget(
        _bar(style: McGlassStyle.liquid, onItemSelected: (_) {}),
      );
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(McBottomBar));
      expect(bar.bottom, 852);
      // GlassTabBar keeps 20pt above the capsule as well.
      expect(bar.height, margin + McBottomBar.height + 20);
      final label = tester.getRect(find.text('首页').first);
      expect(label.bottom, lessThan(852 - margin));
      expect(label.top, greaterThan(852 - margin - McBottomBar.height));
    });
  }

  for (final (style, colors, selected, unselected) in [
    (
      McGlassStyle.liquid,
      McColors.light,
      const Color(0xFF0055B2),
      const Color(0xFF000000),
    ),
    (
      McGlassStyle.liquid,
      McColors.dark,
      const Color(0xFF6CB5FF),
      const Color(0xFFFFFFFF),
    ),
    (
      McGlassStyle.frosted,
      McColors.light,
      const Color(0xFF007AFF),
      const Color(0xFF666666),
    ),
    (
      McGlassStyle.frosted,
      McColors.dark,
      const Color(0xFF0A84FF),
      McColors.dark.secondaryLabel,
    ),
  ]) {
    testWidgets('$style colors in ${colors.brightness}', (tester) async {
      await tester.pumpWidget(
        _bar(style: style, colors: colors, onItemSelected: (_) {}),
      );
      final context = tester.element(find.byType(McBottomBar));
      expect(McBottomBar.selectedColorOf(context).toARGB32(), _near(selected));
      expect(McBottomBar.unselectedColorOf(context), unselected);
      if (style == McGlassStyle.liquid) return;
      Color? colorOf(String label) =>
          DefaultTextStyle.of(tester.element(find.text(label))).style.color;
      expect(colorOf('首页'), selected);
      expect(colorOf('我的'), unselected);
    });
  }

  testWidgets('the selected color follows the accent', (tester) async {
    const accent = Color(0xFF34C759);
    final colors = McColors.light.copyWith(primary: accent);
    for (final style in McGlassStyle.values) {
      await tester.pumpWidget(
        _bar(style: style, colors: colors, onItemSelected: (_) {}),
      );
      final color = McBottomBar.selectedColorOf(
        tester.element(find.byType(McBottomBar)),
      );
      expect(HSVColor.fromColor(color).hue, closeTo(135, 2));
      if (style == McGlassStyle.frosted) expect(color, accent);
    }
  });

  testWidgets('switches between capsule and full-width bar', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _bar(style: McGlassStyle.liquid, onItemSelected: (_) {}),
    );
    await tester.pumpAndSettle();
    expect(find.byType(McGlass), findsNothing);
    await tester.pumpWidget(_bar(onItemSelected: (_) {}));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(McGlass)).width, 393);
  });

  testWidgets('shrinks labels wider than their tab', (tester) async {
    _phone(tester, width: 320);
    await tester.pumpWidget(
      _bar(
        labels: const ['Accueil', 'Emploi du temps', 'Notes', 'Profil'],
        onItemSelected: (_) {},
      ),
    );
    final label = find.text('Emploi du temps');
    expect(
      tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
      isFalse,
    );
    expect(tester.getRect(label).width, lessThanOrEqualTo(320 / 4));
  });

  for (final (name, from, to, expected) in const [
    ('selected tab to another', 0, 2, [2]),
    ('another tab and slides within it', 2, 2, [2]),
    ('selected tab and back', 0, 0, <int>[]),
  ]) {
    testWidgets('liquid bar reports once when a drag starts on the $name', (
      tester,
    ) async {
      _phone(tester);
      final taps = <int>[];
      var selected = 0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _bar(
            style: McGlassStyle.liquid,
            selectedIndex: selected,
            onItemSelected: (index) {
              taps.add(index);
              setState(() => selected = index);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(McBottomBar));
      Offset tab(int index) =>
          Offset(21 + (393 - 42) / 4 * (index + 0.5), bar.center.dy);

      final gesture = await tester.startGesture(tab(from));
      await tester.pump(const Duration(milliseconds: 200));
      for (final dx in [15.0, 30.0, 15.0]) {
        await gesture.moveTo(tab(from) + Offset(dx, 0));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.moveTo(tab(to));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveBy(Offset.zero);
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, expected);
    });
  }

  testWidgets('liquid icons keep their size with large text', (tester) async {
    _phone(tester);
    Future<double> iconHeight(double scale) async {
      await tester.pumpWidget(
        _bar(
          style: McGlassStyle.liquid,
          textScale: scale,
          onItemSelected: (_) {},
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.byIcon(CupertinoIcons.book).first).height;
    }

    final normal = await iconHeight(1);
    expect(await iconHeight(3), closeTo(normal, 1));
  });

  for (final style in McGlassStyle.values) {
    testWidgets('$style announces badges once, after the label', (
      tester,
    ) async {
      _phone(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _bar(
          style: style,
          onItemSelected: (_) {},
          badges: const ['3', '12', '', ''],
          badgeLabels: const [null, '12 条未读', null, '有更新'],
        ),
      );
      await tester.pumpAndSettle();
      for (final label in ['首页\n3', '课表\n12 条未读', '成绩', '我的\n有更新']) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
      }
      // Nothing else in the tree mentions the badge.
      expect(find.bySemanticsLabel(RegExp('3|12|更新')), findsNWidgets(3));
      expect(
        tester.getSemantics(find.bySemanticsLabel('首页\n3')),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      handle.dispose();
    });

    for (final direction in TextDirection.values) {
      testWidgets('$style badges leave the layout alone in $direction', (
        tester,
      ) async {
        _phone(tester, width: 320);
        Future<List<Rect>> layout(List<String?> badges) async {
          await tester.pumpWidget(
            _bar(
              style: style,
              textScale: 2,
              textDirection: direction,
              badges: badges,
              onItemSelected: (_) {},
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          return [
            for (final finder in [
              find.byIcon(CupertinoIcons.book),
              find.byIcon(CupertinoIcons.book_fill),
              for (final label in ['首页', '课表', '成绩', '我的']) find.text(label),
            ])
              for (final element in finder.evaluate())
                tester.getRect(find.byWidget(element.widget).first),
          ];
        }

        final plain = await layout(const [null, null, null, null]);
        expect(await layout(const ['99+', '', '1', '99+']), plain);

        // At the end of the icon, whichever side that is.
        final badge = tester.getCenter(find.text('1').first).dx;
        final label = tester.getCenter(find.text('成绩').first).dx;
        expect(
          badge,
          direction == TextDirection.ltr ? greaterThan(label) : lessThan(label),
        );
      });
    }

    for (final colors in [McColors.light, McColors.dark]) {
      testWidgets('$style paints badges untinted in ${colors.brightness}', (
        tester,
      ) async {
        _phone(tester);
        await tester.pumpWidget(
          RepaintBoundary(
            child: _bar(
              style: style,
              colors: colors,
              badges: const ['', '', '8', null],
              onItemSelected: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final (:width, :bytes) = (await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          return (width: image.width, bytes: data!);
        }))!;
        Color pixel(Offset at) {
          final i = (at.dy.round() * width + at.dx.round()) * 4;
          return Color.fromARGB(
            bytes.getUint8(i + 3),
            bytes.getUint8(i),
            bytes.getUint8(i + 1),
            bytes.getUint8(i + 2),
          );
        }

        // Selected and unselected dot.
        for (final icon in [
          find.byIcon(CupertinoIcons.book_fill).first,
          find
              .byIcon(CupertinoIcons.book)
              .at(style == McGlassStyle.liquid ? 1 : 0),
        ]) {
          expect(
            pixel(tester.getRect(icon).topRight + const Offset(-1, 2)),
            colors.destructive,
          );
        }
        // Left of the digit, inside the capsule.
        final digit = tester.getRect(find.text('8').first);
        expect(
          pixel(digit.centerLeft - const Offset(2, 0)),
          colors.destructive,
        );
      });
    }
  }
}

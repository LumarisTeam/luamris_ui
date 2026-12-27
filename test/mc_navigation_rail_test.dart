import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

const _labels = ['首页', '课表', '通知', '我的'];

Widget _rail({
  ValueChanged<int>? onItemSelected,
  int selectedIndex = 0,
  List<String> labels = _labels,
  String? badge,
  String? badgeSemanticLabel,
  Widget? leading,
  Widget? trailing,
  double width = 88,
  bool enableHaptics = true,
  McColors colors = McColors.light,
  McGlassStyle style = McGlassStyle.frosted,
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
  final home = Row(
    children: [
      McNavigationRail(
        items: [
          for (final (index, label) in labels.indexed)
            McBottomBarItem(
              icon: const Icon(CupertinoIcons.bell),
              selectedIcon: const Icon(CupertinoIcons.bell_fill),
              label: label,
              badge: index == 2 ? badge : null,
              badgeSemanticLabel: index == 2 ? badgeSemanticLabel : null,
            ),
        ],
        selectedIndex: selectedIndex,
        onItemSelected: onItemSelected ?? (_) {},
        leading: leading,
        trailing: trailing,
        width: width,
        enableHaptics: enableHaptics,
      ),
      const Expanded(child: SizedBox.expand()),
    ],
  );
  return cupertino
      ? CupertinoApp(builder: wrap, home: home)
      : MaterialApp(builder: wrap, home: home);
}

void _screen(
  WidgetTester tester,
  Size size, {
  FakeViewPadding padding = FakeViewPadding.zero,
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
}

ShapeDecoration _decorationOf(WidgetTester tester, String label) =>
    tester
            .widget<AnimatedContainer>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .decoration!
        as ShapeDecoration;

void main() {
  setUp(() => McGlassTheme.debugLiquidSupportedOverride = true);
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final cupertino in [false, true]) {
    for (final style in McGlassStyle.values) {
      testWidgets('taps and semantics, $style, cupertino: $cupertino', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final taps = <int>[];
        await tester.pumpWidget(
          _rail(
            style: style,
            cupertino: cupertino,
            badge: '5',
            badgeSemanticLabel: '5 条未读',
            onItemSelected: taps.add,
          ),
        );
        for (final (index, label) in ['首页', '课表', '通知\n5 条未读', '我的'].indexed) {
          final item = find.bySemanticsLabel(label);
          expect(item, findsOneWidget);
          expect(
            tester.getSemantics(item),
            isSemantics(
              isButton: true,
              isSelected: index == 0,
              isFocusable: true,
              hasTapAction: true,
            ),
          );
        }
        await tester.tap(find.text('通知'));
        // Selected item again: hosts use it to return to the root page.
        await tester.tap(find.text('首页'));
        await tester.pumpAndSettle();
        expect(taps, [2, 0]);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }
  }

  testWidgets('haptics only when the selection changes', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(_rail());
    await tester.tap(find.text('首页'));
    expect(haptics, isEmpty);
    await tester.tap(find.text('课表'));
    expect(haptics, ['HapticFeedbackType.selectionClick']);
    await tester.pumpWidget(_rail(enableHaptics: false));
    await tester.tap(find.text('课表'));
    expect(haptics, hasLength(1));
    await tester.pumpAndSettle();
  });

  for (final direction in TextDirection.values) {
    testWidgets('covers the leading inset in $direction', (tester) async {
      _screen(
        tester,
        const Size(1000, 800),
        padding: const FakeViewPadding(left: 50, right: 30, top: 24),
      );
      await tester.pumpWidget(_rail(textDirection: direction));
      final isLtr = direction == TextDirection.ltr;
      expect(
        tester.getRect(find.byType(McNavigationRail)),
        isLtr
            ? const Rect.fromLTRB(0, 0, 138, 800)
            : const Rect.fromLTRB(1000 - 118, 0, 1000, 800),
      );
      final item = tester.getRect(find.byType(AnimatedContainer).first);
      expect(item.width, 88 - 16);
      expect(item.top, greaterThanOrEqualTo(24));
      expect(item.center.dx, isLtr ? 50 + 44 : 1000 - 30 - 44);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('scrolls on a short screen and keeps every item reachable', (
    tester,
  ) async {
    _screen(tester, const Size(667, 320));
    final taps = <int>[];
    var trailingTaps = 0;
    await tester.pumpWidget(
      _rail(
        textScale: 2,
        onItemSelected: taps.add,
        leading: const SizedBox(height: 40),
        trailing: GestureDetector(
          onTap: () => trailingTaps++,
          child: const Text('退出'),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(McNavigationRail), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('我的'));
    await tester.tap(find.text('退出'));
    await tester.pumpAndSettle();
    expect(taps, [3]);
    expect(trailingTaps, 1);
  });

  testWidgets('leaves the primary scroll controller to the page', (
    tester,
  ) async {
    await tester.pumpWidget(_rail());
    final context = tester.element(find.byType(McNavigationRail));
    expect(PrimaryScrollController.of(context).hasClients, isFalse);
  });

  testWidgets('trailing sits at the bottom when there is room', (tester) async {
    _screen(tester, const Size(1000, 800));
    await tester.pumpWidget(
      _rail(trailing: const SizedBox(key: ValueKey('trailing'), height: 40)),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('trailing'))).bottom,
      800 - McSpacing.sm,
    );
  });

  testWidgets('long labels shrink into the item', (tester) async {
    await tester.pumpWidget(
      _rail(
        width: 72,
        textScale: 2,
        labels: const ['Accueil', 'Emploi du temps', 'Notifications'],
      ),
    );
    expect(tester.takeException(), isNull);
    final item = tester.getRect(find.byType(AnimatedContainer).at(1));
    final label = tester.getRect(find.text('Emploi du temps'));
    expect(label.left, greaterThanOrEqualTo(item.left));
    expect(label.right, lessThanOrEqualTo(item.right));
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('Emploi du temps'))
          .didExceedMaxLines,
      isFalse,
    );
  });

  testWidgets('a badge does not move icon or label', (tester) async {
    await tester.pumpWidget(_rail());
    List<Rect> layout() => [
      tester.getRect(find.byIcon(CupertinoIcons.bell).at(1)),
      tester.getRect(find.text('通知')),
      tester.getRect(find.byType(McNavigationRail)),
    ];
    final plain = layout();
    for (final badge in ['', '99+']) {
      await tester.pumpWidget(_rail(badge: badge));
      expect(layout(), plain);
    }
  });

  testWidgets('keyboard focus and activation', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(_rail(onItemSelected: taps.add));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(taps, [1, 1]);
  });

  for (final colors in [McColors.light, McColors.dark]) {
    testWidgets('selection, hover and background in ${colors.brightness}', (
      tester,
    ) async {
      await tester.pumpWidget(_rail(colors: colors, reduceMotion: true));
      expect(
        _decorationOf(tester, '首页').color,
        colors.primary.withValues(alpha: 0.12),
      );
      expect(_decorationOf(tester, '课表').color!.a, 0);
      Color? labelColor(String label) =>
          tester.widget<Text>(find.text(label)).style!.color;
      expect(labelColor('首页'), colors.primary);
      expect(labelColor('课表'), colors.secondaryLabel);
      final background =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(McNavigationRail),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(background.color, colors.groupedBackground);
      expect(background.color!.a, 1);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('课表')));
      await tester.pumpAndSettle();
      expect(_decorationOf(tester, '课表').color, colors.selectionFill);
    });
  }

  testWidgets('-1 selects nothing', (tester) async {
    await tester.pumpWidget(_rail(selectedIndex: -1));
    for (final label in _labels) {
      expect(_decorationOf(tester, label).color!.a, 0);
    }
  });
}

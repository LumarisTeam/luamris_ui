import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  McActionSheetOption(value: 1, label: '跟随系统'),
  McActionSheetOption(value: 2, label: '浅色'),
  McActionSheetOption(value: 3, label: '深色'),
];

Widget _button(void Function(BuildContext context) onPressed) => Center(
  child: Builder(
    builder: (context) => CupertinoButton(
      onPressed: () => onPressed(context),
      child: const Text('open'),
    ),
  ),
);

Widget _materialApp(Widget home) => MaterialApp(
  theme: McThemeData.materialTheme(McColors.light),
  home: Scaffold(body: home),
);

Widget _cupertinoApp(Widget home) => CupertinoApp(
  builder: (context, child) =>
      McThemeData.wrap(colors: McColors.light, child: child!),
  home: CupertinoPageScaffold(child: home),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

TextStyle _styleOf(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!;

void main() {
  setUp(() => McGlassTheme.debugLiquidSupportedOverride = null);
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final liquid in [false, true]) {
    group(liquid ? 'liquid' : 'frosted', () {
      setUp(() => McGlassTheme.debugLiquidSupportedOverride = liquid);

      for (final (name, app) in [
        ('MaterialApp', _materialApp),
        ('CupertinoApp', _cupertinoApp),
      ]) {
        testWidgets('returns the value, or null when dismissed, in $name', (
          tester,
        ) async {
          final results = <Object?>[];
          await tester.pumpWidget(
            app(
              _button((context) async {
                results.add(
                  await showMcActionSheet(
                    context: context,
                    title: '外观',
                    message: '选择显示模式',
                    options: _options,
                  ),
                );
              }),
            ),
          );

          await _open(tester);
          expect(find.text('外观'), findsOneWidget);
          expect(find.text('选择显示模式'), findsOneWidget);
          expect(
            find.byType(CupertinoActionSheet),
            liquid ? findsNothing : findsOneWidget,
          );
          expect(find.byIcon(CupertinoIcons.check_mark), findsNothing);
          await tester.tap(find.text('浅色'));
          await tester.pumpAndSettle();

          await _open(tester);
          await tester.tap(find.text('Cancel'));
          await tester.pumpAndSettle();

          await _open(tester);
          await tester.tapAt(const Offset(5, 5));
          await tester.pumpAndSettle();

          expect(results, [2, null, null]);
          expect(find.byType(McActionSheet), findsNothing);
        });
      }

      for (final direction in TextDirection.values) {
        testWidgets('marks the selected option and keeps labels centered on a '
            'narrow phone with large text, ${direction.name}', (tester) async {
          tester.view
            ..physicalSize = const Size(320, 568)
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await tester.pumpWidget(
            MaterialApp(
              theme: McThemeData.materialTheme(McColors.light),
              builder: (context, child) =>
                  Directionality(textDirection: direction, child: child!),
              home: _button(
                (context) => showMcActionSheet(
                  context: context,
                  options: _options,
                  selectedValue: 2,
                ),
              ),
            ),
          );
          await _open(tester);

          expect(tester.takeException(), isNull);
          for (final option in _options) {
            final label = find.text(option.label, skipOffstage: false);
            expect(
              tester.getCenter(label).dx,
              moreOrLessEquals(160, epsilon: 0.01),
            );
            expect(
              tester
                  .getSize(
                    find.ancestor(
                      of: label,
                      matching: find.byType(McActionSheetAction),
                    ),
                  )
                  .height,
              greaterThanOrEqualTo(44),
            );
          }

          final check = find.byIcon(CupertinoIcons.check_mark);
          expect(check, findsOneWidget);
          final selected = _styleOf(tester, '浅色');
          expect(selected.color, McColors.light.primary);
          expect(selected.fontWeight, FontWeight.w600);
          expect(_styleOf(tester, '深色').color, McColors.light.foreground);
          expect(tester.widget<Icon>(check).color, McColors.light.primary);
          expect(
            tester.getCenter(check).dx,
            direction == TextDirection.ltr
                ? greaterThan(tester.getRect(find.text('浅色')).right)
                : lessThan(tester.getRect(find.text('浅色')).left),
          );
        });
      }

      testWidgets('rows are buttons that say whether they are selected', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          _materialApp(
            _button(
              (context) => showMcActionSheet(
                context: context,
                options: _options,
                selectedValue: 2,
              ),
            ),
          ),
        );
        await _open(tester);

        for (final option in _options) {
          expect(
            tester.getSemantics(find.text(option.label)),
            isSemantics(
              label: option.label,
              isButton: true,
              hasTapAction: true,
              hasSelectedState: true,
              isSelected: option.value == 2,
            ),
          );
        }
        semantics.dispose();
      });

      testWidgets('follows the theme around the caller', (tester) async {
        await tester.pumpWidget(
          _materialApp(
            Theme(
              data: McThemeData.materialTheme(McColors.dark),
              child: DefaultTextStyle(
                style: const TextStyle(letterSpacing: 9),
                maxLines: 1,
                child: _button(
                  (context) => showMcActionSheet(
                    context: context,
                    options: _options,
                    selectedValue: 2,
                  ),
                ),
              ),
            ),
          ),
        );
        await _open(tester);

        final sheet = tester.element(find.text('深色'));
        expect(CupertinoTheme.brightnessOf(sheet), Brightness.dark);
        expect(_styleOf(tester, '深色').color, McColors.dark.foreground);
        expect(_styleOf(tester, '浅色').color, McColors.dark.primary);
        expect(_styleOf(tester, '深色').letterSpacing, isNot(9));
        expect(DefaultTextStyle.of(sheet).maxLines, isNull);
      });

      testWidgets('fades in place when motion is reduced', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(
          _materialApp(
            _button(
              (context) =>
                  showMcActionSheet(context: context, options: _options),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final early = tester.getCenter(find.text('浅色'));
        await tester.pumpAndSettle();
        expect(tester.getCenter(find.text('浅色')), early);
      });
    });
  }

  testWidgets('uses the glass style around the caller', (tester) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    await tester.pumpWidget(
      _materialApp(
        McGlassTheme(
          style: McGlassStyle.frosted,
          child: _button(
            (context) => showMcActionSheet(context: context, options: _options),
          ),
        ),
      ),
    );
    await _open(tester);
    expect(find.byType(CupertinoActionSheet), findsOneWidget);
  });

  testWidgets('a record tells a none option from a dismissal', (tester) async {
    final results = <({String? tag})?>[];
    await tester.pumpWidget(
      _materialApp(
        _button((context) async {
          results.add(
            await showMcActionSheet<({String? tag})>(
              context: context,
              selectedValue: (tag: null),
              cancelText: '取消',
              options: const [
                McActionSheetOption(value: (tag: null), label: '无标签'),
                McActionSheetOption(value: (tag: 'a'), label: '标签'),
              ],
            ),
          );
        }),
      ),
    );

    await _open(tester);
    expect(_styleOf(tester, '无标签').color, McColors.light.primary);
    await tester.tap(find.text('无标签'));
    await tester.pumpAndSettle();
    await _open(tester);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(results, [(tag: null), null]);
  });

  testWidgets('draws icons, destructive and default options', (tester) async {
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
    await tester.pumpWidget(
      _materialApp(
        _button(
          (context) => showMcActionSheet(
            context: context,
            options: const [
              McActionSheetOption(value: 1, label: '分享', isDefault: true),
              McActionSheetOption(
                value: 2,
                label: '删除',
                icon: CupertinoIcons.trash,
                isDestructive: true,
              ),
              McActionSheetOption(
                value: 3,
                label: '青色',
                icon: CupertinoIcons.circle_fill,
                iconColor: Color(0xFF00FFFF),
              ),
            ],
          ),
        ),
      ),
    );
    await _open(tester);

    expect(_styleOf(tester, '分享').fontWeight, FontWeight.w600);
    final red = _styleOf(tester, '删除').color;
    expect(red, isNot(_styleOf(tester, '分享').color));
    expect(tester.widget<Icon>(find.byIcon(CupertinoIcons.trash)).color, red);
    expect(
      tester.widget<Icon>(find.byIcon(CupertinoIcons.circle_fill)).color,
      const Color(0xFF00FFFF),
    );

    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('two taps in one frame keep the page below', (tester) async {
    McGlassTheme.debugLiquidSupportedOverride = true;
    await tester.pumpWidget(_materialApp(const Text('first page')));
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          CupertinoPageRoute<void>(
            builder: (_) => _button(
              (context) =>
                  showMcActionSheet(context: context, options: _options),
            ),
          ),
        );
    await tester.pumpAndSettle();
    await _open(tester);

    await tester.tap(find.text('浅色'));
    await tester.tap(find.text('深色'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('can open in the nearest navigator', (tester) async {
    await tester.pumpWidget(
      _materialApp(
        Navigator(
          onGenerateRoute: (_) => CupertinoPageRoute<void>(
            builder: (_) => _button(
              (context) => showMcActionSheet(
                context: context,
                options: _options,
                useRootNavigator: false,
              ),
            ),
          ),
        ),
      ),
    );
    await _open(tester);
    expect(
      find.ancestor(
        of: find.byType(McActionSheet),
        matching: find.byType(Navigator),
      ),
      findsNWidgets(2),
    );
  });
}

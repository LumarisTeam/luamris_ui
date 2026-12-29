import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:luamris_ui/luamris_ui.dart';

Widget wrap(
  Widget child, {
  bool reduced = false,
  double width = 360,
  double textScale = 1,
}) => MaterialApp(
  theme: McThemeData.materialTheme(McColors.light),
  home: MediaQuery(
    data: MediaQueryData(
      disableAnimations: reduced,
      textScaler: TextScaler.linear(textScale),
    ),
    child: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
);

void main() {
  testWidgets('long press offers a native paste action for mobile keyboards', (
    tester,
  ) async {
    final controller = TextEditingController();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async =>
          call.method == 'Clipboard.getData' ? {'text': '204-861'} : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(wrap(McCodeField(controller: controller)));
    await tester.longPress(find.byType(AnimatedContainer).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paste'));
    await tester.pumpAndSettle();
    expect(controller.text, '204861');
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets(
    'long press renders localized paste menu in CupertinoApp without flutter_localizations',
    (tester) async {
      final controller = TextEditingController();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': '654321'} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        CupertinoApp(
          locale: const Locale('zh'),
          supportedLocales: const [Locale('zh')],
          localizationsDelegates: const [
            GlobalCupertinoLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          builder: (context, child) => McThemeData.wrap(child: child!),
          home: CupertinoPageScaffold(
            child: Center(
              child: SizedBox(
                width: 360,
                child: McCodeField(controller: controller),
              ),
            ),
          ),
        ),
      );
      await tester.longPress(find.byType(AnimatedContainer).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('粘贴'), findsOneWidget);
      await tester.tap(find.text('粘贴'));
      await tester.pumpAndSettle();
      expect(controller.text, '654321');
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );

  testWidgets(
    'long press falls back to default paste label when CupertinoLocalizations is absent',
    (tester) async {
      final controller = TextEditingController();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': '987654'} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        WidgetsApp(
          color: McColors.light.background,
          builder: (context, child) => McThemeData.wrap(
            colors: McColors.light,
            child: child!,
          ),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: Center(
            child: SizedBox(
              width: 360,
              child: McCodeField(controller: controller),
            ),
          ),
        ),
      );
      await tester.longPress(find.byType(AnimatedContainer).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Paste'), findsOneWidget);
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      expect(controller.text, '987654');
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
  testWidgets('paste filters digits, limits six and completes once per edit', (
    tester,
  ) async {
    final controller = TextEditingController();
    final completed = <String>[];
    await tester.pumpWidget(
      wrap(McCodeField(controller: controller, onCompleted: completed.add)),
    );
    await tester.enterText(find.byType(CupertinoTextField), '204-86199');
    expect(controller.text, '204861');
    expect(completed, ['204861']);
    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    expect(completed, ['204861']);
    await tester.enterText(find.byType(CupertinoTextField), '20486');
    await tester.enterText(find.byType(CupertinoTextField), '204861');
    expect(completed, ['204861', '204861']);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('focus ring crosses separator and retargets continuously', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    await tester.pumpWidget(
      wrap(McCodeField(controller: controller, focusNode: focus)),
    );
    focus.requestFocus();
    await tester.pump();
    double ringX() {
      final boxes = tester.widgetList<DecoratedBox>(find.byType(DecoratedBox));
      final ring = boxes.firstWhere(
        (w) =>
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).border?.top.width == 1.5,
      );
      return tester.getTopLeft(find.byWidget(ring)).dx;
    }

    final start = ringX();
    controller.value = const TextEditingValue(
      text: '123',
      selection: TextSelection.collapsed(offset: 3),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final middle = ringX();
    expect(middle, greaterThan(start));
    controller.value = const TextEditingValue(
      text: '',
      selection: TextSelection.collapsed(offset: 0),
    );
    await tester.pump();
    expect(ringX(), closeTo(middle, .01));
    await tester.pumpAndSettle();
    expect(ringX(), closeTo(start, .1));
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    focus.dispose();
  });

  testWidgets('late status cannot lock edited input', (tester) async {
    final controller = TextEditingController(text: '123456');
    Widget build() => wrap(
      McCodeField(
        controller: controller,
        status: McCodeStatus.success,
        statusCode: '123456',
      ),
    );
    await tester.pumpWidget(build());
    expect(
      tester
          .widget<CupertinoTextField>(find.byType(CupertinoTextField))
          .readOnly,
      isTrue,
    );
    controller.text = '654321';
    await tester.pump();
    expect(
      tester
          .widget<CupertinoTextField>(find.byType(CupertinoTextField))
          .readOnly,
      isFalse,
    );
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('form validation reads controller and updates after editing', (
    tester,
  ) async {
    final key = GlobalKey<FormState>();
    final controller = TextEditingController();
    await tester.pumpWidget(
      wrap(
        Form(
          key: key,
          child: McCodeField(
            controller: controller,
            validator: (v) => v?.length == 6 ? null : 'Six digits required',
          ),
        ),
      ),
    );
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Six digits required'), findsOneWidget);
    await tester.enterText(find.byType(CupertinoTextField), '123456');
    expect(key.currentState!.validate(), isTrue);
    await tester.pump();
    expect(find.text('Six digits required'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets(
    'narrow layout, large type and reduced motion settle immediately',
    (tester) async {
      await tester.pumpWidget(
        wrap(const McCodeField(), reduced: true, width: 240, textScale: 2),
      );
      await tester.enterText(find.byType(CupertinoTextField), '204861');
      await tester.pump();
      expect(find.byType(ImageFiltered), findsNothing);
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).duration,
        Duration.zero,
      );
      for (final box in tester.widgetList<AnimatedContainer>(
        find.byType(AnimatedContainer),
      )) {
        expect(box.duration, Duration.zero);
      }
    },
  );

  testWidgets('native input remains accessible as one editable field', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      wrap(const McCodeField(semanticLabel: 'Verification code')),
    );
    expect(find.bySemanticsLabel('Verification code'), findsOneWidget);
    expect(find.byType(EditableText), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'replacing dependencies preserves ownership and removes listeners',
    (tester) async {
      final controller = TextEditingController(text: '123');
      final next = TextEditingController(text: '456');
      final focus = FocusNode();
      await tester.pumpWidget(wrap(McCodeField(controller: controller)));
      await tester.pumpWidget(
        wrap(McCodeField(controller: next, focusNode: focus)),
      );
      controller.text = '999';
      await tester.pump();
      expect(find.text('4'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      next.text = '000';
      controller.dispose();
      next.dispose();
      focus.dispose();
      expect(tester.takeException(), isNull);
    },
  );
}

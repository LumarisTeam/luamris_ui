import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/cupertino.dart' as native;
import 'package:luamris_ui/luamris_ui.dart';

import 'package:example/pages/code_field_demo.dart';

Widget wrap(
  Widget child, {
  bool reduced = false,
  double scale = 1,
  Brightness brightness = Brightness.light,
}) => CupertinoApp(
  theme: CupertinoThemeData(brightness: brightness),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: reduced,
      textScaler: TextScaler.linear(scale),
    ),
    child: McThemeData.wrap(child: child!),
  ),
  home: child,
);

void main() {
  testWidgets('code demo verifies, allows correction and resets success', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const CodeFieldDemo()));
    await tester.enterText(find.byType(native.CupertinoTextField), '111111');
    await tester.pump();
    expect(find.text('正在验证…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pumpAndSettle();
    expect(find.text('验证码不正确，点选任意一位即可修改。'), findsOneWidget);
    await tester.enterText(find.byType(native.CupertinoTextField), '204861');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pumpAndSettle();
    expect(find.text('验证成功，可以重新体验。'), findsOneWidget);
    await tester.tap(find.text('清空重试'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<native.CupertinoTextField>(
            find.byType(native.CupertinoTextField),
          )
          .controller!
          .text,
      isEmpty,
    );
    expect(find.text('输入六位数字后自动验证。'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'resend invalidates pending validation and disposal cancels timers',
    (tester) async {
      await tester.pumpWidget(wrap(const CodeFieldDemo()));
      await tester.tap(find.text('填入示例'));
      await tester.pump();
      expect(find.text('正在验证…'), findsOneWidget);
      await tester.tap(find.text('重新发送'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('已模拟重新发送，请输入验证码。'), findsOneWidget);
      expect(find.text('验证成功，可以重新体验。'), findsNothing);
      await tester.tap(find.text('填入示例'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    },
  );

  for (final page in [const CodeFieldDemo()]) {
    testWidgets(
      '${page.runtimeType} fits narrow screens with large type and reduced motion',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          wrap(page, reduced: true, scale: 2, brightness: Brightness.dark),
        );
        await tester.pumpAndSettle();
        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}

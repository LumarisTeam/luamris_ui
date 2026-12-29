import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:luamris_ui/src/widgets/mc_section_rows.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {McColors? colors}) {
  return MaterialApp(
    theme: McThemeData.materialTheme(colors ?? McColors.light),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('McFormSection & McField (Cupertino HIG)', () {
    testWidgets(
      'McFormSection renders header, footer, hairline dividers, and grouped fields',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const McFormSection(
              header: Text('个人资料'),
              footer: Text('用于校园账号识别'),
              labelWidth: 80,
              children: [
                McField.text(
                  key: Key('name'),
                  label: '用户名',
                  placeholder: '必填',
                ),
                McField.text(
                  key: Key('email'),
                  label: '邮箱',
                  placeholder: 'name@example.com',
                ),
              ],
            ),
          ),
        );

        expect(find.text('个人资料'), findsOneWidget);
        expect(find.text('用于校园账号识别'), findsOneWidget);
        expect(find.text('用户名'), findsOneWidget);
        expect(find.text('邮箱'), findsOneWidget);
        final rows = tester.allRenderObjects
            .whereType<RenderMcSectionRows>()
            .toSet()
            .single;
        expect(rows.separators, hasLength(1));

        // Single-line grouped rows have comfortable 52pt minimum height.
        expect(
          tester.getSize(find.byKey(const Key('name'))).height,
          greaterThanOrEqualTo(52),
        );
        expect(
          tester.getSize(find.byKey(const Key('email'))).height,
          greaterThanOrEqualTo(52),
        );

        // Inside McFormSection, McField renders borderless with an empty
        // BoxDecoration (never null, so disabled CupertinoTextField does not
        // paint an unrounded gray fill).
        final nameTextField = tester.widget<CupertinoTextField>(
          find.descendant(
            of: find.byKey(const Key('name')),
            matching: find.byType(CupertinoTextField),
          ),
        );
        expect(nameTextField.decoration, const BoxDecoration());
        expect(nameTextField.clearButtonMode, OverlayVisibilityMode.editing);
      },
    );

    testWidgets(
      'McField standalone renders filled style with label, helper, and focus border',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Padding(
              padding: EdgeInsets.all(16),
              child: McField.text(
                key: Key('standalone'),
                label: '邀请码',
                placeholder: '输入邀请码',
                helper: '区分大小写',
              ),
            ),
          ),
        );

        expect(find.text('邀请码'), findsOneWidget);
        expect(find.text('区分大小写'), findsOneWidget);
        expect(
          tester.getSize(find.byKey(const Key('standalone'))).height,
          greaterThanOrEqualTo(52),
        );

        // Tap to focus and verify no exceptions during focus border transition.
        await tester.tap(find.byType(CupertinoTextField));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('McField.password toggles obscured text via eye button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const McFormSection(
            children: [
              McField.password(
                key: Key('pwd'),
                label: '密码',
                placeholder: '请输入密码',
              ),
            ],
          ),
        ),
      );

      CupertinoTextField readField() => tester.widget<CupertinoTextField>(
        find.descendant(
          of: find.byKey(const Key('pwd')),
          matching: find.byType(CupertinoTextField),
        ),
      );

      expect(readField().obscureText, isTrue);
      expect(find.byIcon(CupertinoIcons.eye), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.eye));
      await tester.pumpAndSettle();

      expect(readField().obscureText, isFalse);
      expect(find.byIcon(CupertinoIcons.eye_slash), findsOneWidget);
    });

    testWidgets(
      'McField inside McFormSection shows validation error and hides helper',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        await tester.pumpWidget(
          _wrap(
            Form(
              key: formKey,
              child: McFormSection(
                children: [
                  McField.text(
                    label: '邮箱',
                    placeholder: 'name@example.com',
                    helper: '请使用校内邮箱',
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? '邮箱格式不正确' : null,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('请使用校内邮箱'), findsOneWidget);
        expect(find.text('邮箱格式不正确'), findsNothing);

        formKey.currentState!.validate();
        await tester.pumpAndSettle();

        expect(find.text('请使用校内邮箱'), findsNothing);
        expect(find.text('邮箱格式不正确'), findsOneWidget);
      },
    );

    testWidgets('McFormRow enforces 44pt height and renders prefix/child/error', (
      tester,
    ) async {
      var switched = false;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => McFormSection(
              children: [
                McFormRow(
                  key: const Key('switch-row'),
                  prefix: const Text('开启通知'),
                  helper: const Text('每日早 8 点推送'),
                  child: CupertinoSwitch(
                    value: switched,
                    onChanged: (v) => setState(() => switched = v),
                  ),
                ),
                const McFormRow(
                  key: Key('error-row'),
                  prefix: Text('校区'),
                  showChevron: true,
                  error: Text('请选择校区'),
                  child: Text('未选择'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const Key('switch-row'))).height,
        greaterThanOrEqualTo(52),
      );
      expect(find.text('每日早 8 点推送'), findsOneWidget);
      expect(find.text('请选择校区'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.chevron_right), findsOneWidget);

      await tester.tap(find.byType(CupertinoSwitch));
      await tester.pumpAndSettle();
      expect(switched, isTrue);
    });

    testWidgets(
      'disabled McField omits unrounded disabled fill and hides clear button',
      (tester) async {
        final titleController = TextEditingController(text: '测试标题');
        final filledController = TextEditingController(text: '独立输入');
        addTearDown(titleController.dispose);
        addTearDown(filledController.dispose);

        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                McFormSection(
                  children: [
                    McField.text(
                      key: const Key('grouped-disabled'),
                      controller: titleController,
                      enabled: false,
                      clearButtonMode: OverlayVisibilityMode.editing,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                McField.text(
                  key: const Key('filled-disabled'),
                  controller: filledController,
                  enabled: false,
                  clearButtonMode: OverlayVisibilityMode.editing,
                ),
              ],
            ),
          ),
        );

        for (final key in const [
          Key('grouped-disabled'),
          Key('filled-disabled'),
        ]) {
          final tfFinder = find.descendant(
            of: find.byKey(key),
            matching: find.byType(CupertinoTextField),
          );
          final tf = tester.widget<CupertinoTextField>(tfFinder);
          expect(tf.decoration, const BoxDecoration());
          expect(tf.clearButtonMode, OverlayVisibilityMode.never);

          final containers = tester.widgetList<Container>(
            find.descendant(of: tfFinder, matching: find.byType(Container)),
          );
          for (final container in containers) {
            expect(container.color, isNull);
            final decoration = container.decoration;
            if (decoration is BoxDecoration) {
              expect(decoration.color, isNull);
            }
          }
        }
      },
    );

    testWidgets('renders cleanly in dark mode', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const McFormSection(
            header: Text('暗黑模式'),
            children: [
              McField.text(label: '姓名', placeholder: '请输入'),
              McField.password(label: '密码', placeholder: '请输入'),
            ],
          ),
          colors: McColors.dark,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

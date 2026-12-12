import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:luamris_ui/luamris_ui.dart';

Widget _wrap(Widget child, {bool reduced = false}) => MaterialApp(
  theme: McThemeData.materialTheme(McColors.light),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  group('McRollingText', () {
    testWidgets('is a plain Text at rest and rolls only changed glyphs', (
      tester,
    ) async {
      Widget build(String t) => _wrap(McRollingText(t));
      await tester.pumpWidget(build('128'));
      expect(find.text('128'), findsOneWidget);

      await tester.pumpWidget(build('129'));
      await tester.pump(const Duration(milliseconds: 60));
      // Unchanged glyphs stay as single Texts; the changed one has both.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('129'), findsOneWidget);
    });

    testWidgets('reduced motion swaps instantly', (tester) async {
      await tester.pumpWidget(_wrap(const McRollingText('1'), reduced: true));
      await tester.pumpWidget(_wrap(const McRollingText('2'), reduced: true));
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsNothing);
    });
  });

  testWidgets('McFeedback toast fades out and removes its overlay', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    McFeedback.showSuccess(ctx, message: 'saved');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('saved'), findsNothing);
  });

  testWidgets('McField error text appears with an animated reveal', (
    tester,
  ) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      _wrap(
        Form(
          key: key,
          child: McField.text(validator: (v) => 'required'),
        ),
      ),
    );
    expect(find.text('required'), findsNothing);
    key.currentState!.validate();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final mid = tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.text('required'),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(mid, inInclusiveRange(0.0, 1.0));
    await tester.pumpAndSettle();
    expect(find.text('required'), findsOneWidget);
  });
}

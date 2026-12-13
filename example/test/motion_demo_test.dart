import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';

import 'package:example/pages/motion_demo.dart';

void main() {
  testWidgets('last motion item is fully visible at the end of the page', (
    tester,
  ) async {
    const size = Size(393, 852);
    const bottomSafeArea = 34.0;
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      CupertinoApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.only(top: 59, bottom: bottomSafeArea),
          ),
          child: McThemeData.wrap(child: child!),
        ),
        home: const MotionDemo(),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();

    final lastCard = find.byType(McCard).last;
    expect(
      tester.getBottomRight(lastCard).dy,
      lessThanOrEqualTo(size.height - bottomSafeArea - 16),
    );
    await tester.tap(find.text('列表项 4（错开 72 ms · E 曲线）'));
    await tester.pump();
    expect(find.text('点击了第 4 项'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });
}

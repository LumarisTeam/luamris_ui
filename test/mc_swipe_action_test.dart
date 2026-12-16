import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';

Widget harness(Widget child, {bool reduceMotion = false}) => CupertinoApp(
  builder: (context, c) => McThemeData.wrap(
    colors: McColors.light,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: c!,
    ),
  ),
  home: CupertinoPageScaffold(
    child: Center(child: SizedBox(width: 340, child: child)),
  ),
);

void main() {
  testWidgets('outside tap closes and reversal interrupts a running snap', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          leftActions: [McSwipeActionItem(label: 'Read', onPressed: () {})],
          rightActions: [McSwipeActionItem(label: 'Delete', onPressed: () {})],
          child: const McListTile(title: Text('Row')),
        ),
      ),
    );
    final row = find.byType(McSwipeAction);
    await tester.drag(row, const Offset(-100, 0));
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.text('Delete'), findsOneWidget);
    await tester.dragFrom(tester.getCenter(row), const Offset(220, 0));
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsNothing);
  });

  testWidgets('vertical scrolling is not captured by swipe actions', (
    tester,
  ) async {
    final scroll = ScrollController();
    await tester.pumpWidget(
      harness(
        SizedBox(
          height: 200,
          child: ListView(
            controller: scroll,
            children: [
              McSwipeAction(
                rightActions: [
                  McSwipeActionItem(label: 'Delete', onPressed: () {}),
                ],
                child: const McListTile(title: Text('Row')),
              ),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      ),
    );
    await tester.drag(find.text('Row'), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(find.text('Delete'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    scroll.dispose();
  });

  testWidgets('reveals both sides without executing and closes after action', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          leftActions: [
            McSwipeActionItem(label: 'Read', onPressed: () => calls++),
          ],
          rightActions: [
            McSwipeActionItem(
              label: 'Delete',
              isDestructive: true,
              onPressed: () => calls++,
            ),
          ],
          child: const McListTile(title: Text('Row')),
        ),
      ),
    );
    expect(find.text('Read'), findsNothing);
    await tester.drag(find.text('Row'), const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsOneWidget);
    expect(calls, 0);
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Read'), findsNothing);
    await tester.drag(find.text('Row'), const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    expect(calls, 1);
  });

  testWidgets('short drag snaps shut and unavailable side stays closed', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          rightActions: [McSwipeActionItem(label: 'Delete', onPressed: () {})],
          child: const McListTile(title: Text('Row')),
        ),
      ),
    );
    await tester.drag(find.text('Row'), const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    await tester.timedDrag(
      find.text('Row'),
      const Offset(-35, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('tap on revealed row closes without triggering its tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          rightActions: [McSwipeActionItem(label: 'Delete', onPressed: () {})],
          child: McListTile(title: const Text('Row'), onTap: () => taps++),
        ),
      ),
    );
    await tester.drag(find.text('Row'), const Offset(-100, 0));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.byType(McSwipeAction)));
    await tester.pumpAndSettle();
    expect(taps, 0);
    expect(find.text('Delete'), findsNothing);
    await tester.tap(find.text('Row'));
    expect(taps, 1);
  });

  testWidgets(
    'reduced motion settles immediately and disabled rows do not swipe',
    (tester) async {
      Widget row(bool enabled) => McSwipeAction(
        enabled: enabled,
        rightActions: [McSwipeActionItem(label: 'Delete', onPressed: () {})],
        child: const McListTile(title: Text('Row')),
      );
      await tester.pumpWidget(harness(row(true), reduceMotion: true));
      await tester.drag(find.text('Row'), const Offset(-100, 0));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('Delete'), findsOneWidget);
      await tester.pumpWidget(harness(row(false)));
      await tester.drag(find.text('Row'), const Offset(-100, 0));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
    },
  );

  testWidgets('actions are accessible without swiping', (tester) async {
    final semantics = tester.ensureSemantics();
    var calls = 0;
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          rightActions: [
            McSwipeActionItem(label: 'Delete', onPressed: () => calls++),
          ],
          child: const McListTile(title: Text('Row')),
        ),
      ),
    );
    final node = tester.getSemantics(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.customSemanticsActions?.isNotEmpty ?? false),
      ),
    );
    final actions = node.getSemanticsData().customSemanticsActionIds!;
    tester.binding.performSemanticsAction(
      ui.SemanticsActionEvent(
        type: SemanticsAction.customAction,
        viewId: tester.view.viewId,
        nodeId: node.id,
        arguments: actions.single,
      ),
    );
    expect(calls, 1);
    semantics.dispose();
  });
}

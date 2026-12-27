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

  testWidgets(
    'full swipe right triggers first left action and closes the row',
    (tester) async {
      final triggered = <String>[];
      await tester.pumpWidget(
        harness(
          McSwipeAction(
            allowLeftFullSwipe: true,
            leftActions: [
              McSwipeActionItem(
                label: 'Read',
                onPressed: () => triggered.add('Read'),
              ),
              McSwipeActionItem(
                label: 'Pin',
                onPressed: () => triggered.add('Pin'),
              ),
            ],
            child: const McListTile(title: Text('Row')),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(McSwipeAction)),
      );
      await gesture.moveBy(const Offset(240, 0));
      await tester.pump();
      expect(triggered, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(triggered, ['Read']);
      expect(find.text('Read'), findsNothing);
    },
  );

  testWidgets(
    'full swipe left triggers outermost (last) right action and closes',
    (tester) async {
      final triggered = <String>[];
      await tester.pumpWidget(
        harness(
          McSwipeAction(
            allowRightFullSwipe: true,
            rightActions: [
              McSwipeActionItem(
                label: 'Star',
                onPressed: () => triggered.add('Star'),
              ),
              McSwipeActionItem(
                label: 'Delete',
                isDestructive: true,
                onPressed: () => triggered.add('Delete'),
              ),
            ],
            child: const McListTile(title: Text('Row')),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(McSwipeAction)),
      );
      await gesture.moveBy(const Offset(-250, 0));
      await tester.pump();
      expect(triggered, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(triggered, ['Delete']);
      expect(find.text('Delete'), findsNothing);
    },
  );

  testWidgets('pulling back below threshold disarms full swipe', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          allowRightFullSwipe: true,
          rightActions: [
            McSwipeActionItem(label: 'Delete', onPressed: () => calls++),
          ],
          child: const McListTile(title: Text('Row')),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(McSwipeAction)),
    );
    await gesture.moveBy(const Offset(-250, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(140, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('disabling full swipe per side prevents direct trigger', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          allowLeftFullSwipe: false,
          allowRightFullSwipe: false,
          leftActions: [
            McSwipeActionItem(label: 'Read', onPressed: () => calls++),
          ],
          rightActions: [
            McSwipeActionItem(label: 'Delete', onPressed: () => calls++),
          ],
          child: const McListTile(title: Text('Row')),
        ),
      ),
    );

    final leftGesture = await tester.startGesture(
      tester.getCenter(find.byType(McSwipeAction)),
    );
    await leftGesture.moveBy(const Offset(280, 0));
    await tester.pump();
    await leftGesture.up();
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.text('Read'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    final rightGesture = await tester.startGesture(
      tester.getCenter(find.byType(McSwipeAction)),
    );
    await rightGesture.moveBy(const Offset(-280, 0));
    await tester.pump();
    await rightGesture.up();
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('full swipe with reduceMotion triggers and settles immediately', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          allowRightFullSwipe: true,
          rightActions: [
            McSwipeActionItem(label: 'Delete', onPressed: () => calls++),
          ],
          child: const McListTile(title: Text('Row')),
        ),
        reduceMotion: true,
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(McSwipeAction)),
    );
    await gesture.moveBy(const Offset(-250, 0));
    await tester.pump();
    await gesture.up();
    await tester.pump();

    expect(calls, 1);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('by default a long swipe runs nothing and leaves the pane open', (
    tester,
  ) async {
    final calls = <String>[];
    await tester.pumpWidget(
      harness(
        McSwipeAction(
          leftActions: [
            McSwipeActionItem(label: 'Read', onPressed: () => calls.add('r')),
          ],
          rightActions: [
            McSwipeActionItem(label: 'Delete', onPressed: () => calls.add('d')),
          ],
          child: const McListTile(title: Text('Row')),
        ),
      ),
    );
    final row = find.byType(McSwipeAction);
    for (final (offset, label) in [
      (const Offset(330, 0), 'Read'),
      (const Offset(-330, 0), 'Delete'),
    ]) {
      final gesture = await tester.startGesture(tester.getCenter(row));
      await gesture.moveBy(offset);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      expect(find.text(label), findsOneWidget);
      expect(tester.getSize(find.text(label)).width, greaterThan(0));
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('an outside tap only animates rows that are open or moving', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++)
              McSwipeAction(
                rightActions: [
                  McSwipeActionItem(label: 'Delete $i', onPressed: () {}),
                ],
                child: McListTile(title: Text('Row $i')),
              ),
          ],
        ),
      ),
    );
    const outside = Offset(20, 20);
    await tester.pumpAndSettle();

    await tester.tapAt(outside);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);

    // Only the open row runs its spring.
    await tester.drag(find.text('Row 2'), const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete 2'), findsOneWidget);
    await tester.tapAt(outside);
    expect(tester.binding.transientCallbackCount, 1);
    await tester.pumpAndSettle();
    expect(find.text('Delete 2'), findsNothing);

    // A row still on its way open turns back.
    await tester.drag(find.text('Row 3'), const Offset(-60, 0));
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.tapAt(outside);
    await tester.pumpAndSettle();
    expect(find.text('Delete 3'), findsNothing);
  });
}

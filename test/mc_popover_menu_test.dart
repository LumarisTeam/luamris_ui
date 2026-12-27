import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:luamris_ui/luamris_ui.dart';

Widget _trigger({String label = '打开'}) {
  return SizedBox(width: 200, height: 48, child: Center(child: Text(label)));
}

Widget _app(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

/// Runs [body] and returns how many [CurvedAnimation]s it left undisposed.
Future<int> _leakedCurves(Future<void> Function() body) async {
  final live = <Object>{};
  void listen(ObjectEvent event) {
    if (event.object is! CurvedAnimation) return;
    if (event is ObjectCreated) live.add(event.object);
    if (event is ObjectDisposed) live.remove(event.object);
  }

  FlutterMemoryAllocations.instance.addListener(listen);
  try {
    await body();
  } finally {
    FlutterMemoryAllocations.instance.removeListener(listen);
  }
  return live.length;
}

void main() {
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final target in ['选项 C', '禁用项', '外部', '取消']) {
    testWidgets('drag previews and releases on $target', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(
        _app(
          Center(
            child: McPopoverMenu<String>(
              items: const [
                McPopoverMenuItem(value: 'a', label: '选项 A'),
                McPopoverMenuItem(value: 'b', label: '禁用项', enabled: false),
                McPopoverMenuItem(value: 'c', label: '选项 C'),
              ],
              onSelected: selected.add,
              child: _trigger(),
            ),
          ),
        ),
      );
      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('选项 A')),
      );
      await gesture.moveTo(tester.getCenter(find.text('选项 C')));
      await tester.pump();
      expect(selected, isEmpty);
      if (target == '外部') {
        await gesture.moveTo(const Offset(20, 20));
      } else if (target == '禁用项') {
        await gesture.moveTo(tester.getCenter(find.text('禁用项')));
      }
      if (target == '取消') {
        await gesture.cancel();
      } else {
        await gesture.up();
      }
      await tester.pumpAndSettle();
      expect(selected, target == '选项 C' ? ['c'] : isEmpty);
      expect(
        find.text('选项 A'),
        target == '选项 C' ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('long press trigger can slide into an upward menu', (
    tester,
  ) async {
    final selected = <String>[];
    await tester.pumpWidget(
      _app(
        Align(
          alignment: Alignment.bottomCenter,
          child: McPopoverMenu<String>(
            openOnLongPress: true,
            items: const [
              McPopoverMenuItem(value: 'a', label: '选项 A'),
              McPopoverMenuItem(value: 'b', label: '选项 B'),
            ],
            onSelected: selected.add,
            child: _trigger(),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('打开')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await gesture.moveTo(tester.getCenter(find.text('选项 A')));
    await tester.pump();
    expect(selected, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selected, ['a']);
  });

  testWidgets('scrolling a long menu does not select on release', (
    tester,
  ) async {
    final selected = <int>[];
    await tester.pumpWidget(
      _app(
        Align(
          alignment: Alignment.topCenter,
          child: McPopoverMenu<int>(
            items: List.generate(
              30,
              (i) => McPopoverMenuItem(value: i, label: '条目 $i'),
            ),
            onSelected: selected.add,
            child: _trigger(),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.text('条目 5'));
    await tester.drag(find.text('条目 5'), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('条目 5')).dy, lessThan(before.dy));
    expect(selected, isEmpty);
    expect(find.text('条目 5'), findsOneWidget);
  });

  testWidgets('reopens while closing and after rebuilding the trigger', (
    tester,
  ) async {
    var open = false;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: McPopoverMenu<String>(
              items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
              onSelected: (_) {},
              onOpenChanged: (value) => setState(() => open = value),
              child: _trigger(label: open ? '关闭' : '打开'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.text('关闭')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tester.getCenter(find.text('打开')));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);

    await tester.tap(find.text('选项 A'));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsNothing);
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard skips disabled rows and restores trigger focus', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [
              McPopoverMenuItem(value: 'a', label: '选项 A'),
              McPopoverMenuItem(value: 'b', label: '选项 B', enabled: false),
              McPopoverMenuItem(value: 'c', label: '选项 C'),
            ],
            onSelected: (value) => selected = value,
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final trigger = FocusManager.instance.primaryFocus;
    expect(trigger?.debugLabel, 'Popover trigger');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('选项 A'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CompositedTransformFollower),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(selected, 'c');
    expect(find.text('选项 A'), findsNothing);
    expect(FocusManager.instance.primaryFocus, same(trigger));

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('选项 A'), findsNothing);
    expect(FocusManager.instance.primaryFocus, same(trigger));
  });

  testWidgets('reduced motion opens without scaling on a pointer tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: McPopoverMenu<String>(
                items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
                onSelected: (_) {},
                child: _trigger(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pump();
    expect(find.text('选项 A'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CompositedTransformFollower),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('opens, selects an item and closes', (tester) async {
    String? selected;
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [
              McPopoverMenuItem(value: 'a', label: '选项 A'),
              McPopoverMenuItem(value: 'b', label: '选项 B'),
            ],
            onSelected: (value) => selected = value,
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);
    expect(find.text('选项 B'), findsOneWidget);

    await tester.tap(find.text('选项 B'));
    await tester.pumpAndSettle();

    expect(selected, 'b');
    expect(find.text('选项 A'), findsNothing);
  });

  testWidgets('closes when the barrier is tapped', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            onSelected: (_) {},
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    expect(find.text('选项 A'), findsNothing);
  });

  testWidgets('a tap over the trigger hits the barrier and closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            onSelected: (_) {},
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);

    // The barrier covers the trigger while open, so this tap hits the barrier.
    await tester.tapAt(tester.getCenter(find.text('打开')));
    await tester.pumpAndSettle();

    expect(find.text('选项 A'), findsNothing);
  });

  testWidgets('selected item shows a checkmark', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<int>(
            items: const [
              McPopoverMenuItem(value: 0, label: '第一学期'),
              McPopoverMenuItem(value: 1, label: '第二学期'),
            ],
            selectedValue: 1,
            onSelected: (_) {},
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(find.byIcon(CupertinoIcons.checkmark), findsOneWidget);
  });

  testWidgets('disabled items do not fire onSelected and keep the menu open', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [
              McPopoverMenuItem(value: 'a', label: '选项 A', enabled: false),
            ],
            onSelected: (value) => selected = value,
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('选项 A'));
    await tester.pumpAndSettle();

    expect(selected, isNull);
    expect(find.text('选项 A'), findsOneWidget);
  });

  testWidgets('flips above the trigger when there is no room below', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Align(
          alignment: Alignment.bottomCenter,
          child: McPopoverMenu<String>(
            items: const [
              McPopoverMenuItem(value: 'a', label: '选项 A'),
              McPopoverMenuItem(value: 'b', label: '选项 B'),
              McPopoverMenuItem(value: 'c', label: '选项 C'),
            ],
            onSelected: (_) {},
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    final follower = tester.widget<CompositedTransformFollower>(
      find.byType(CompositedTransformFollower),
    );
    expect(follower.targetAnchor, Alignment.topLeft);
    expect(follower.followerAnchor, Alignment.bottomLeft);
  });

  testWidgets('opens below when there is room', (tester) async {
    await tester.pumpWidget(
      _app(
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: McPopoverMenu<String>(
              items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
              onSelected: (_) {},
              child: _trigger(),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    final follower = tester.widget<CompositedTransformFollower>(
      find.byType(CompositedTransformFollower),
    );
    expect(follower.targetAnchor, Alignment.bottomLeft);
    expect(follower.followerAnchor, Alignment.topLeft);
  });

  testWidgets('matchTriggerWidth sizes the menu to the trigger', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            matchTriggerWidth: true,
            onSelected: (_) {},
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    final size = tester.getSize(find.byType(CompositedTransformFollower));
    expect(size.width, 200);
  });

  testWidgets('uses a custom width and background color', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            width: 280,
            backgroundColor: const Color(0xFF102030),
            onSelected: (_) {},
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(CompositedTransformFollower)).width, 280);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == const Color(0xFF102030),
      ),
      findsOneWidget,
    );
  });

  testWidgets('closes when another route covers the menu', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            onSelected: (_) {},
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('新页面')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('选项 A'), findsNothing);
    expect(find.text('新页面'), findsOneWidget);
  });

  testWidgets('can open on long press without stealing taps', (tester) async {
    var tapped = false;
    String? selected;

    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            openOnTap: false,
            openOnLongPress: true,
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            onSelected: (value) => selected = value,
            child: GestureDetector(
              onTap: () => tapped = true,
              child: _trigger(),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
    expect(find.text('选项 A'), findsNothing);

    await tester.longPress(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsOneWidget);

    await tester.tap(find.text('选项 A'));
    await tester.pumpAndSettle();
    expect(selected, 'a');
  });

  testWidgets('onOpenChanged reports open and closed', (tester) async {
    final states = <bool>[];
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            onSelected: (_) {},
            onOpenChanged: states.add,
            child: _trigger(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(states, [true]);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(states, [true, false]);
  });

  for (final liquid in [false, true]) {
    testWidgets('leaves no curve behind, liquid=$liquid', (tester) async {
      McGlassTheme.debugLiquidSupportedOverride = liquid;
      final leaked = await _leakedCurves(() async {
        await tester.pumpWidget(
          _app(
            Center(
              child: McPopoverMenu<String>(
                items: const [
                  McPopoverMenuItem(value: 'a', label: '选项 A'),
                  McPopoverMenuItem(value: 'b', label: '选项 B'),
                ],
                onSelected: (_) {},
                child: _trigger(),
              ),
            ),
          ),
        );
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.text('打开'));
          await tester.pumpAndSettle();
          final gesture = await tester.startGesture(
            tester.getCenter(find.text('选项 A')),
          );
          await gesture.moveTo(tester.getCenter(find.text('选项 B')));
          await tester.pump();
          await gesture.up();
          await tester.pumpAndSettle();
          expect(find.text('选项 A'), findsNothing);
        }
        await tester.pumpWidget(const SizedBox());
      });
      expect(leaked, 0);
    });
  }

  testWidgets('fades in and out on separate curves', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: McPopoverMenu<String>(
            items: const [McPopoverMenuItem(value: 'a', label: '选项 A')],
            onSelected: (_) {},
            child: _trigger(),
          ),
        ),
      ),
    );
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byType(McGlass),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    await tester.tap(find.text('打开'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 85));
    expect(opacity(), closeTo(Curves.easeOutCubic.transform(0.5), 0.001));

    // Closing half way leaves along the exit curve.
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 22));
    expect(opacity(), closeTo(McMotion.curveX.transform(0.3), 0.001));
    await tester.pumpAndSettle();

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(opacity(), 1);
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 55));
    expect(opacity(), closeTo(McMotion.curveX.transform(0.5), 0.001));
    await tester.pumpAndSettle();
    expect(find.text('选项 A'), findsNothing);
  });
}

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';

void main() {
  test('McMotion Apple spring presets match Cupertino calibration', () {
    final std = McMotion.appleStandard;
    final stdRatio = std.damping / (2 * math.sqrt(std.mass * std.stiffness));
    expect(stdRatio, closeTo(1.0, 0.001));

    final seg = McMotion.appleSegmented;
    final segRatio = seg.damping / (2 * math.sqrt(seg.mass * seg.stiffness));
    expect(segRatio, closeTo(1.0, 0.001));

    // Popover open has gentle bounce (< 1.0 damping ratio), close is critically damped.
    final open = McMotion.applePopoverOpen;
    final openRatio =
        open.damping / (2 * math.sqrt(open.mass * open.stiffness));
    expect(openRatio, lessThan(1.0));

    final close = McMotion.applePopoverClose;
    final closeRatio =
        close.damping / (2 * math.sqrt(close.mass * close.stiffness));
    expect(closeRatio, closeTo(1.0, 0.01));
  });

  testWidgets('McHaptics triggers on iOS and respects enabled flag', (
    tester,
  ) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(() {
      McHaptics.enabled = true;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await McHaptics.selection();
      await McHaptics.light();
      await McHaptics.medium();
      await McHaptics.heavy();
      expect(calls, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.heavyImpact',
      ]);

      calls.clear();
      McHaptics.enabled = false;
      await McHaptics.selection();
      expect(calls, isEmpty);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('McButton uses clear Cupertino pressedOpacity', (tester) async {
    await tester.pumpWidget(
      CupertinoApp(
        builder: (context, child) =>
            McThemeData.wrap(colors: McColors.light, child: child!),
        home: Column(
          children: [
            McButton.primary(onPressed: () {}, child: const Text('Primary')),
            McButton.ghost(onPressed: () {}, child: const Text('Ghost')),
          ],
        ),
      ),
    );

    final buttons = tester
        .widgetList<CupertinoButton>(find.byType(CupertinoButton))
        .toList();
    expect(buttons[0].pressedOpacity, 0.68);
    expect(buttons[1].pressedOpacity, 0.45);
  });

  testWidgets(
    'showMcBottomSheet supports upward rubber-band stretch and full-surface drag',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var dismissed = false;
      await tester.pumpWidget(
        CupertinoApp(
          builder: (context, child) =>
              McThemeData.wrap(colors: McColors.light, child: child!),
          home: Builder(
            builder: (context) => Center(
              child: McButton.primary(
                onPressed: () {
                  showMcBottomSheet<void>(
                    context: context,
                    detents: const [0.4, 0.8],
                    initialDetentIndex: 1,
                    builder: (_) => const SizedBox(
                      height: 200,
                      child: Center(child: Text('Sheet Body')),
                    ),
                  ).then((_) => dismissed = true);
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet Body'), findsOneWidget);

      // Drag upward past max detent — should stretch smoothly without throwing,
      // then settle back cleanly on release.
      final bodyCenter = tester.getCenter(find.text('Sheet Body'));
      final upward = await tester.startGesture(bodyCenter);
      await upward.moveBy(const Offset(0, -120));
      await tester.pump();
      await upward.up();
      await tester.pumpAndSettle();
      expect(dismissed, isFalse);

      // Drag downward directly on the sheet body (not just the grabber) to dismiss.
      await tester.fling(find.text('Sheet Body'), const Offset(0, 420), 1200);
      await tester.pumpAndSettle();
      expect(dismissed, isTrue);
    },
  );
}

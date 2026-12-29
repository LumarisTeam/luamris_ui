import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:luamris_ui/luamris_ui.dart';

Widget _app(Widget Function(BuildContext context) home) {
  return CupertinoApp(
    builder: (context, child) =>
        McThemeData.wrap(colors: McColors.light, child: child!),
    home: CupertinoPageScaffold(child: Builder(builder: home)),
  );
}

/// The grabber is the sheet's only vertical-drag target.
Finder _grabber() => find.byWidgetPredicate(
  (widget) =>
      widget is RawGestureDetector &&
      widget.gestures.keys.contains(VerticalDragGestureRecognizer),
);

void main() {
  Future<void> usePhoneSurface(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> openSheet(
    WidgetTester tester, {
    double bottomInset = 0,
    bool floating = true,
    bool showCloseButton = true,
    bool showHandle = true,
    List<double> detents = const [],
    int initialDetentIndex = 0,
    double? maxHeight,
    bool reduceMotion = false,
  }) async {
    if (reduceMotion) {
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    }
    await tester.pumpWidget(
      _app(
        (context) => Center(
          child: CupertinoButton(
            onPressed: () => showMcBottomSheet(
              context: context,
              showHandle: showHandle,
              showCloseButton: showCloseButton,
              floating: floating,
              bottomInset: bottomInset,
              detents: detents,
              initialDetentIndex: initialDetentIndex,
              maxHeight: maxHeight,
              builder: (_) => const Padding(
                padding: EdgeInsets.all(24),
                child: Text('sheet body'),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('grabber drags the sheet down and dismisses it', (tester) async {
    await usePhoneSurface(tester);
    await openSheet(tester);
    expect(find.text('sheet body'), findsOneWidget);

    final grabber = _grabber();
    expect(grabber, findsOneWidget);

    final restingTop = tester.getTopLeft(find.text('sheet body')).dy;
    final gesture = await tester.startGesture(tester.getCenter(grabber));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      tester.getTopLeft(find.text('sheet body')).dy,
      greaterThan(restingTop),
      reason: 'the sheet should follow the finger',
    );

    await gesture.moveBy(const Offset(0, 120));
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('sheet body'), findsNothing);
  });

  testWidgets('a short slow drag springs back instead of dismissing', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await openSheet(tester);

    final restingTop = tester.getTopLeft(find.text('sheet body')).dy;
    final gesture = await tester.startGesture(tester.getCenter(_grabber()));
    for (var i = 0; i < 4; i++) {
      await gesture.moveBy(const Offset(0, 5));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('sheet body'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('sheet body')).dy,
      moreOrLessEquals(restingTop, epsilon: 0.01),
    );
  });

  testWidgets(
    'detents open at the selected height and snap in both directions',
    (tester) async {
      await usePhoneSurface(tester);
      await openSheet(
        tester,
        detents: [0.3, 0.6, 0.85],
        initialDetentIndex: 1,
        maxHeight: 600,
        bottomInset: 60,
      );

      void expectHeight(double height) {
        final top = tester.getTopLeft(_grabber()).dy;
        expect(top, closeTo(844 - 60 - height, 0.01));
      }

      expectHeight(360);
      final gesture = await tester.startGesture(tester.getCenter(_grabber()));
      await gesture.moveBy(const Offset(0, -125));
      await tester.pump();
      expect(tester.getTopLeft(_grabber()).dy, inExclusiveRange(274, 424));
      await gesture.up();
      await tester.pumpAndSettle();
      expectHeight(510);

      await tester.fling(_grabber(), const Offset(0, 60), 1100);
      await tester.pumpAndSettle();
      expectHeight(360);

      await tester.timedDrag(
        _grabber(),
        const Offset(0, 210),
        const Duration(milliseconds: 700),
      );
      await tester.pumpAndSettle();
      expectHeight(180);

      await tester.fling(_grabber(), const Offset(0, 60), 1100);
      await tester.pumpAndSettle();
      expect(find.text('sheet body'), findsNothing);
    },
  );

  testWidgets('reduced motion settles at the detent on the next frame', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await openSheet(
      tester,
      detents: [0.3, 0.6],
      maxHeight: 600,
      reduceMotion: true,
    );

    final gesture = await tester.startGesture(tester.getCenter(_grabber()));
    await gesture.moveBy(const Offset(0, -130));
    await tester.pump();
    expect(tester.getTopLeft(_grabber()).dy, inExclusiveRange(484, 664));

    await gesture.up();
    await tester.pump();
    expect(tester.getTopLeft(_grabber()).dy, closeTo(484, 0.01));
  });

  testWidgets('highest detent docks and moves safe padding inside', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    tester.view.padding = const FakeViewPadding(
      left: 20,
      right: 12,
      bottom: 34,
    );
    await openSheet(tester, detents: [0.6, 0.85]);

    final surface = find.byType(BackdropFilter);
    final floatingRect = tester.getRect(surface);
    expect(floatingRect.left, 28);
    expect(floatingRect.right, 370);
    expect(floatingRect.bottom, 802);

    final gesture = await tester.startGesture(tester.getCenter(_grabber()));
    await gesture.moveBy(const Offset(0, -140));
    await tester.pump();
    expect(tester.getRect(surface).left, inExclusiveRange(0, 28));
    await gesture.up();
    await tester.pumpAndSettle();

    final dockedRect = tester.getRect(surface);
    expect(dockedRect.left, 0);
    expect(dockedRect.right, 390);
    expect(dockedRect.bottom, 844);
    expect(dockedRect.height, closeTo((844 - 40 - 34 - 8) * 0.85, 0.01));
    expect(tester.getRect(_grabber()).left, 20);
    final content = find.ancestor(
      of: find.text('sheet body'),
      matching: find.byType(Column),
    );
    expect(tester.getRect(content).bottom, 810);

    await tester.fling(_grabber(), const Offset(0, 60), 1100);
    await tester.pumpAndSettle();
    expect(tester.getRect(surface), floatingRect);
  });

  testWidgets('cancelled detent drag settles without dismissing', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await openSheet(tester, detents: [0.4, 0.8]);
    final restingTop = tester.getTopLeft(_grabber()).dy;

    final gesture = await tester.startGesture(tester.getCenter(_grabber()));
    await gesture.moveBy(const Offset(0, 140));
    await tester.pump();
    expect(tester.getTopLeft(_grabber()).dy, greaterThan(restingTop + 96));

    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_grabber()).dy, closeTo(restingTop, 0.01));
  });

  testWidgets('bottomInset lifts the phone sheet above a tab bar', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await openSheet(tester, bottomInset: 60);

    // 844 tall screen, 60 taken by the tab bar, then the 24 padding of the
    // sheet content.
    expect(
      tester.getBottomLeft(find.text('sheet body')).dy,
      moreOrLessEquals(844 - 60 - 24, epsilon: 0.5),
    );
  });

  testWidgets('tablets get no grabber and no drag target', (tester) async {
    await openSheet(tester, detents: [0.4, 0.8]);
    expect(find.text('sheet body'), findsOneWidget);
    expect(_grabber(), findsNothing);
  });

  testWidgets('floating sheet keeps a gap on every side', (tester) async {
    await usePhoneSurface(tester);
    await openSheet(tester);

    final topLeft = tester.getTopLeft(find.text('sheet body'));
    final bottomLeft = tester.getBottomLeft(find.text('sheet body'));

    // 8 horizontal inset + 24 content padding.
    expect(topLeft.dx, moreOrLessEquals(32, epsilon: 0.5));
    // 8 bottom inset + 24 content padding.
    expect(bottomLeft.dy, moreOrLessEquals(844 - 8 - 24, epsilon: 0.5));
    // The handle is on by default; the close button is explicitly enabled by
    // the helper.
    expect(_grabber(), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.xmark), findsOneWidget);
  });

  testWidgets('close button dismisses the sheet', (tester) async {
    await usePhoneSurface(tester);
    await openSheet(tester);

    await tester.tap(find.byIcon(CupertinoIcons.xmark));
    await tester.pumpAndSettle();

    expect(find.text('sheet body'), findsNothing);
  });

  testWidgets('close button is opt-in', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      _app(
        (context) => Center(
          child: CupertinoButton(
            onPressed: () => showMcBottomSheet(
              context: context,
              builder: (_) => const Text('sheet body'),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('sheet body'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.xmark), findsNothing);
  });

  testWidgets('showCloseButton false hides the close button', (tester) async {
    await usePhoneSurface(tester);
    await openSheet(tester, showCloseButton: false);

    expect(find.byIcon(CupertinoIcons.xmark), findsNothing);
    expect(find.text('sheet body'), findsOneWidget);
  });

  testWidgets('floating false attaches the sheet to the bottom edge', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await openSheet(tester, floating: false, showCloseButton: false);

    final topLeft = tester.getTopLeft(find.text('sheet body'));
    final bottomLeft = tester.getBottomLeft(find.text('sheet body'));

    expect(topLeft.dx, moreOrLessEquals(24, epsilon: 0.5));
    expect(bottomLeft.dy, moreOrLessEquals(844 - 24, epsilon: 0.5));
  });

  testWidgets('header leaves room for scrollable content under maxHeight', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      _app(
        (context) => Center(
          child: CupertinoButton(
            onPressed: () => showMcBottomSheet(
              context: context,
              showHandle: true,
              showCloseButton: true,
              scrollable: true,
              contentPadding: const EdgeInsets.all(24),
              maxHeight: 300,
              builder: (_) => Column(
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 40, child: Text('row $i')),
                ],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('row 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('keyboard', () {
    const keyboard = 300.0;

    void setKeyboard(WidgetTester tester, double height) {
      tester.view.viewInsets = FakeViewPadding(bottom: height);
      // As the platform does: what the keyboard covers is no longer padding.
      final viewPadding = tester.view.viewPadding.bottom;
      tester.view.padding = FakeViewPadding(
        bottom: height >= viewPadding ? 0 : viewPadding - height,
      );
    }

    Future<void> show(
      WidgetTester tester, {
      required WidgetBuilder builder,
      double bottomInset = 0,
      bool floating = true,
      List<double> detents = const [],
      double? maxHeight,
      bool scrollable = false,
      bool avoidKeyboard = true,
    }) async {
      late BuildContext page;
      await tester.pumpWidget(
        _app((context) {
          page = context;
          return const SizedBox();
        }),
      );
      showMcBottomSheet<void>(
        context: page,
        bottomInset: bottomInset,
        floating: floating,
        detents: detents,
        maxHeight: maxHeight,
        scrollable: scrollable,
        avoidKeyboard: avoidKeyboard,
        builder: builder,
      );
      await tester.pumpAndSettle();
    }

    Rect surfaceRect(WidgetTester tester) =>
        tester.getRect(find.byType(McGlass));

    testWidgets('tall sheets consume the top safe area exactly once', (
      tester,
    ) async {
      await usePhoneSurface(tester);
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      await show(
        tester,
        builder: (_) =>
            const SafeArea(key: ValueKey("body"), child: SizedBox.expand()),
      );
      expect(surfaceRect(tester).top, 62);
      expect(surfaceRect(tester).bottom, 802);
      expect(
        MediaQuery.paddingOf(tester.element(find.byKey(const ValueKey("body"))))
            .top,
        0,
      );
      tester.view.padding = const FakeViewPadding(top: 62);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      expect(surfaceRect(tester).top, 62);
      expect(surfaceRect(tester).bottom, 844 - keyboard - 8);
    });

    for (final liquid in [false, true]) {
      testWidgets('lifts the phone sheet and limits it, liquid=$liquid', (
        tester,
      ) async {
        McGlassTheme.debugLiquidSupportedOverride = liquid;
        addTearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);
        await usePhoneSurface(tester);
        tester.view.viewPadding = const FakeViewPadding(bottom: 34);
        setKeyboard(tester, 0);
        await show(tester, builder: (_) => const SizedBox(height: 2000));
        expect(surfaceRect(tester).top, closeTo(40, 0.01));
        expect(surfaceRect(tester).bottom, closeTo(844 - 34 - 8, 0.01));

        // While the keyboard is lower than the safe area nothing moves.
        setKeyboard(tester, 20);
        await tester.pump();
        expect(surfaceRect(tester).bottom, closeTo(844 - 34 - 8, 0.01));

        setKeyboard(tester, keyboard);
        await tester.pump();
        expect(surfaceRect(tester).top, closeTo(40, 0.01));
        expect(surfaceRect(tester).bottom, closeTo(844 - keyboard - 8, 0.01));

        setKeyboard(tester, 0);
        await tester.pump();
        expect(surfaceRect(tester).bottom, closeTo(844 - 34 - 8, 0.01));
      });

      testWidgets('scales detents, liquid=$liquid', (tester) async {
        McGlassTheme.debugLiquidSupportedOverride = liquid;
        addTearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);
        await usePhoneSurface(tester);
        tester.view.viewPadding = const FakeViewPadding(bottom: 34);
        setKeyboard(tester, keyboard);
        await show(
          tester,
          detents: [0.5, 0.8],
          builder: (_) => const SizedBox.expand(),
        );
        const available = 844 - 40 - keyboard - 8;
        expect(surfaceRect(tester).height, closeTo(available * 0.5, 0.01));
        expect(surfaceRect(tester).bottom, closeTo(844 - keyboard - 8, 0.01));

        await tester.fling(_grabber(), const Offset(0, -60), 1100);
        await tester.pumpAndSettle();
        expect(surfaceRect(tester).height, closeTo(available * 0.8, 0.01));
        expect(surfaceRect(tester).bottom, closeTo(844 - keyboard, 0.01));
      });
    }

    testWidgets('covers bottomInset instead of adding to it', (tester) async {
      await usePhoneSurface(tester);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      setKeyboard(tester, 0);
      await show(
        tester,
        bottomInset: 60,
        builder: (_) => const SizedBox(height: 100),
      );
      expect(surfaceRect(tester).bottom, closeTo(844 - 94, 0.01));

      // Still behind the tab bar, then above it.
      setKeyboard(tester, 70);
      await tester.pump();
      expect(surfaceRect(tester).bottom, closeTo(844 - 94, 0.01));
      setKeyboard(tester, keyboard);
      await tester.pump();
      expect(surfaceRect(tester).bottom, closeTo(844 - keyboard, 0.01));
    });

    testWidgets('does not take the keyboard off a maxHeight that fits', (
      tester,
    ) async {
      await usePhoneSurface(tester);
      await show(
        tester,
        floating: false,
        maxHeight: 400,
        builder: (_) => const SizedBox(height: 2000),
      );
      final height = surfaceRect(tester).height;
      expect(height, lessThan(844 - 40 - keyboard));

      setKeyboard(tester, keyboard);
      await tester.pump();
      expect(surfaceRect(tester).height, height);
      expect(surfaceRect(tester).bottom, closeTo(844 - keyboard, 0.01));
    });

    testWidgets('centers the tablet dialog above it', (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await show(tester, builder: (_) => const SizedBox(height: 200));
      expect(surfaceRect(tester).center.dy, closeTo(768 / 2, 0.01));

      setKeyboard(tester, keyboard);
      await tester.pump();
      expect(
        surfaceRect(tester).center.dy,
        closeTo((768 - keyboard) / 2, 0.01),
      );
      expect(surfaceRect(tester).height, 200);
    });

    testWidgets('padding by viewInsets in builder is not applied twice', (
      tester,
    ) async {
      await usePhoneSurface(tester);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      setKeyboard(tester, keyboard);
      late MediaQueryData media;
      await show(
        tester,
        builder: (context) {
          media = MediaQuery.of(context);
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: const SizedBox(key: Key('content'), height: 100),
          );
        },
      );
      expect(media.viewInsets.bottom, 0);
      expect(media.padding.bottom, 0);
      expect(media.viewPadding.bottom, 0);
      expect(
        tester.getRect(find.byKey(const Key('content'))).bottom,
        closeTo(844 - keyboard - 8, 0.01),
      );
    });

    for (final avoidKeyboard in [true, false]) {
      testWidgets('does not run builder again, avoidKeyboard=$avoidKeyboard', (
        tester,
      ) async {
        await usePhoneSurface(tester);
        tester.view.viewPadding = const FakeViewPadding(bottom: 34);
        tester.view.padding = const FakeViewPadding(bottom: 34);
        var builds = 0;
        await show(
          tester,
          avoidKeyboard: avoidKeyboard,
          builder: (_) {
            builds++;
            return const SizedBox(height: 100);
          },
        );
        for (final height in [100.0, 200.0, keyboard]) {
          setKeyboard(tester, height);
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(builds, 1);
      });
    }

    testWidgets('avoidKeyboard false leaves the keyboard to builder', (
      tester,
    ) async {
      await usePhoneSurface(tester);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      setKeyboard(tester, keyboard);
      late MediaQueryData media;
      await show(
        tester,
        avoidKeyboard: false,
        bottomInset: 60,
        builder: (context) {
          media = MediaQuery.of(context);
          return const SizedBox(height: 100);
        },
      );
      expect(media.viewInsets.bottom, keyboard);
      expect(media.viewPadding.bottom, 34);
      expect(surfaceRect(tester).bottom, closeTo(844 - 60, 0.01));
    });

    for (final detents in [
      const <double>[],
      const [0.5, 0.8],
    ]) {
      testWidgets('keeps focus and scrolls the field into view, $detents', (
        tester,
      ) async {
        await usePhoneSurface(tester);
        final controller = TextEditingController();
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        await show(
          tester,
          scrollable: true,
          detents: detents,
          builder: (_) => Column(
            children: [
              const SizedBox(height: 300),
              CupertinoTextField(controller: controller, focusNode: focusNode),
              const SizedBox(height: 700),
            ],
          ),
        );
        final field = find.byType(CupertinoTextField);
        final state = tester.state(field);
        await tester.showKeyboard(field);
        await tester.pumpAndSettle();
        final scrollable = tester.state<ScrollableState>(
          find
              .descendant(
                of: find.byType(SingleChildScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        );

        // The platform raises the keyboard over several frames.
        for (final height in [100.0, 200.0, keyboard]) {
          setKeyboard(tester, height);
          await tester.pump();
        }
        await tester.pumpAndSettle();
        final viewport = tester.getRect(find.byType(SingleChildScrollView));
        final caretLine = tester.getRect(find.byType(EditableText));
        expect(viewport.bottom, lessThanOrEqualTo(844 - keyboard));
        expect(caretLine.bottom, lessThanOrEqualTo(viewport.bottom));
        expect(caretLine.top, greaterThanOrEqualTo(viewport.top));
        expect(focusNode.hasFocus, isTrue);

        scrollable.position.jumpTo(120);
        setKeyboard(tester, 0);
        await tester.pumpAndSettle();
        expect(tester.state(field), same(state));
        expect(focusNode.hasFocus, isTrue);
        expect(scrollable.mounted, isTrue);
        expect(scrollable.position.pixels, 120);
      });
    }
  });
}

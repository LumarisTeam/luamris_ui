import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:luamris_ui/luamris_ui.dart';

void main() {
  setUp(() => McGlassTheme.debugLiquidSupportedOverride = null);
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  Widget app(ValueSetter<BuildContext> onContext) => CupertinoApp(
    builder: (context, child) =>
        McThemeData.wrap(colors: McColors.light, child: child!),
    home: Builder(
      builder: (context) {
        onContext(context);
        return const SizedBox.expand();
      },
    ),
  );

  Future<BuildContext> pumpPage(WidgetTester tester) async {
    late BuildContext page;
    await tester.pumpWidget(app((context) => page = context));
    return page;
  }

  /// Lets the toast on screen run out, so no timer is left pending.
  Future<void> finishToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  testWidgets('the future completes when the toast is inserted', (
    tester,
  ) async {
    final page = await pumpPage(tester);
    var completed = 0;
    for (final show in [
      McFeedback.showInfo,
      McFeedback.showSuccess,
      McFeedback.showError,
    ]) {
      show(page, message: 'saved').then((_) => completed++);
    }
    McFeedback.showMessage(page, message: 'saved').then((_) => completed++);
    await tester.pump();

    expect(completed, 4);
    expect(find.text('saved'), findsOneWidget);
    await finishToast(tester);
    expect(find.text('saved'), findsNothing);
  });

  testWidgets('a new toast replaces the current one and gets its full time', (
    tester,
  ) async {
    final page = await pumpPage(tester);
    McFeedback.showInfo(page, message: 'first');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    McFeedback.showInfo(page, message: 'second');
    await tester.pump();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);

    // Past the deadline of the first toast.
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('second'), findsOneWidget);

    await finishToast(tester);
    expect(find.text('second'), findsNothing);
  });

  testWidgets('a toast is replaced during its exit animation', (tester) async {
    final page = await pumpPage(tester);
    McFeedback.showInfo(page, message: 'first');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('first'), findsOneWidget);

    McFeedback.showInfo(page, message: 'second');
    await tester.pump();
    expect(find.text('first'), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('second'), findsOneWidget);

    await finishToast(tester);
    expect(find.text('second'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toasts of different overlays do not replace each other', (
    tester,
  ) async {
    late BuildContext left;
    late BuildContext right;
    await tester.pumpWidget(
      Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(child: app((context) => left = context)),
          Expanded(child: app((context) => right = context)),
        ],
      ),
    );
    McFeedback.showInfo(left, message: 'left');
    McFeedback.showInfo(right, message: 'right');
    await tester.pump();

    expect(find.text('left'), findsOneWidget);
    expect(find.text('right'), findsOneWidget);
    await finishToast(tester);
    expect(find.text('left'), findsNothing);
    expect(find.text('right'), findsNothing);
  });

  testWidgets('an overlay can go away before its toast does', (tester) async {
    final page = await pumpPage(tester);
    McFeedback.showInfo(page, message: 'old');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pumpWidget(const SizedBox());
    final nextPage = await pumpPage(tester);
    McFeedback.showInfo(nextPage, message: 'new');
    await tester.pump();
    expect(find.text('old'), findsNothing);
    expect(find.text('new'), findsOneWidget);

    await finishToast(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a toast disposes its curved animation', (tester) async {
    final page = await pumpPage(tester);
    final alive = <Object>{};
    void track(ObjectEvent event) {
      if (event.object is! CurvedAnimation) return;
      if (event is ObjectCreated) alive.add(event.object);
      if (event is ObjectDisposed) alive.remove(event.object);
    }

    FlutterMemoryAllocations.instance.addListener(track);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(track));

    McFeedback.showInfo(page, message: 'saved');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(alive, isNotEmpty);
    await finishToast(tester);
    expect(find.text('saved'), findsNothing);
    expect(alive, isEmpty);
  });

  for (final liquid in [false, true]) {
    testWidgets('toasts are live regions, liquid=$liquid', (tester) async {
      McGlassTheme.debugLiquidSupportedOverride = liquid;
      final semantics = tester.ensureSemantics();
      final page = await pumpPage(tester);

      SemanticsNode expectAnnounced(String label) {
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        expect(node, isSemantics(label: label, isLiveRegion: true));
        expect(node.childrenCount, 0);
        return node;
      }

      McFeedback.showSuccess(page, title: 'Done', message: 'saved');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final first = expectAnnounced('Done\nsaved');

      // The same text again has to be a new node: engines announce a live
      // region when it appears or when its label changes.
      McFeedback.showSuccess(page, title: 'Done', message: 'saved');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(expectAnnounced('Done\nsaved').id, isNot(first.id));

      McFeedback.showError(page, message: 'failed');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expectAnnounced('failed');
      expect(find.bySemanticsLabel('Done\nsaved'), findsNothing);

      await finishToast(tester);
      semantics.dispose();
    });
  }

  testWidgets('a toast shown from a sheet stays above the keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    final page = await pumpPage(tester);
    late BuildContext sheet;
    showMcBottomSheet<void>(
      context: page,
      builder: (context) {
        sheet = context;
        return const SizedBox(height: 100);
      },
    );
    await tester.pumpAndSettle();

    McFeedback.showInfo(sheet, message: 'saved');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getRect(find.text('saved')).bottom, lessThan(844 - 300));

    // Submitting usually closes the sheet, and the keyboard with it.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    expect(tester.getRect(find.text('saved')).bottom, greaterThan(844 - 100));
    await finishToast(tester);
  });

  testWidgets('confirm falls back to the labels of showMcConfirmDialog', (
    tester,
  ) async {
    final page = await pumpPage(tester);

    Future<List<String?>> labels(Future<bool?> dialog) async {
      await tester.pumpAndSettle();
      final buttons = find.byType(CupertinoButton);
      final texts = tester
          .widgetList<Text>(
            find.descendant(of: buttons, matching: find.byType(Text)),
          )
          .map((text) => text.data)
          .toList();
      await tester.tap(buttons.last);
      await tester.pumpAndSettle();
      expect(await dialog, isTrue);
      return texts;
    }

    final defaults = await labels(
      showMcConfirmDialog(context: page, message: 'sure?'),
    );
    expect(defaults, hasLength(2));
    expect(defaults, everyElement(isNotEmpty));

    expect(await labels(McFeedback.confirm(page, message: 'sure?')), defaults);
    expect(
      await labels(
        McFeedback.confirm(
          page,
          message: 'sure?',
          cancelText: '',
          confirmText: '',
        ),
      ),
      defaults,
    );
    expect(
      await labels(
        McFeedback.confirm(
          page,
          message: 'sure?',
          cancelText: 'No',
          confirmText: 'Yes',
        ),
      ),
      ['No', 'Yes'],
    );
  });
}

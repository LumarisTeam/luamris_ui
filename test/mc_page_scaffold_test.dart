import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

const _top = 47.0;
const _bottom = 34.0;

/// Shows [page] on a phone with a notch and a home indicator.
Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: _top, bottom: _bottom);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: McThemeData.materialTheme(McColors.light), home: page),
  );
}

Widget _rows(int count) => Column(
  children: [
    for (var i = 0; i < count; i++) SizedBox(height: 60, child: Text('row $i')),
  ],
);

class _PaintCounter extends CustomPainter {
  int count = 0;

  @override
  void paint(Canvas canvas, Size size) => count++;

  @override
  bool shouldRepaint(_PaintCounter oldDelegate) => false;
}

double _inlineTitleOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(McAppBar),
        matching: find.byType(AnimatedOpacity),
      ),
    )
    .opacity;

void main() {
  testWidgets('content clears the bar and scrolls to the screen edge', (
    tester,
  ) async {
    await _pump(
      tester,
      const McPageScaffold(
        title: '测试页',
        navigationBarStyle: McNavigationBarStyle.compact,
        maxContentWidth: 600,
        padding: EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: SizedBox(height: 1200, child: Text('正文')),
      ),
    );

    expect(tester.getTopLeft(find.text('正文')).dy, _top + kToolbarHeight + 12);
    expect(tester.getRect(find.byType(CustomScrollView)).bottom, 844);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(
      position.maxScrollExtent,
      _top + kToolbarHeight + 12 + 1200 + 32 + _bottom - 844,
    );
  });

  testWidgets('the builder receives the bar height and safe area', (
    tester,
  ) async {
    EdgeInsets? received;
    await _pump(
      tester,
      McPageScaffold.builder(
        title: '自定义滚动页',
        bodyBuilder: (context, safePadding) {
          received = safePadding;
          return ListView(padding: safePadding, children: const [Text('条目')]);
        },
      ),
    );

    expect(
      received,
      const EdgeInsets.only(top: _top + kToolbarHeight, bottom: _bottom),
    );
    expect(find.text('条目'), findsOneWidget);
  });

  testWidgets('the large title moves into the bar once it scrolled away', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, McPageScaffold(title: 'Courses', child: _rows(30)));
    expect(_inlineTitleOpacity(tester), 0);
    // Screen readers find the title once.
    expect(find.semantics.byLabel('Courses'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_inlineTitleOpacity(tester), 1);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(_inlineTitleOpacity(tester), 0);
    semantics.dispose();
  });

  testWidgets(
    'large-title frosted backdrop stays hidden at rest and appears on scroll',
    (tester) async {
      await _pump(
        tester,
        McGlassTheme(
          style: McGlassStyle.frosted,
          child: McPageScaffold(title: 'Courses', child: _rows(30)),
        ),
      );
      expect(find.byType(McFrostedBar), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -120));
      await tester.pumpAndSettle();
      expect(find.byType(McFrostedBar), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 240));
      await tester.pumpAndSettle();
      expect(find.byType(McFrostedBar), findsNothing);
    },
  );

  testWidgets('scrolling does not repaint the content', (tester) async {
    final painter = _PaintCounter();
    await _pump(
      tester,
      McPageScaffold(
        title: 'Courses',
        child: CustomPaint(painter: painter, size: const Size(100, 3000)),
      ),
    );
    await tester.pumpAndSettle();
    expect(painter.count, 1);

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    for (final offset in [20.0, 200.0, 900.0]) {
      position.jumpTo(offset);
      await tester.pump();
    }
    expect(painter.count, 1);
  });

  testWidgets('content may paint outside of its bounds', (tester) async {
    final boundary = GlobalKey();
    const red = Color(0xFFFF0000);
    await _pump(
      tester,
      RepaintBoundary(
        key: boundary,
        child: const McPageScaffold(
          padding: EdgeInsets.all(40),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [BoxShadow(color: red, spreadRadius: 20)],
            ),
            child: SizedBox(width: 310, height: 100),
          ),
        ),
      ),
    );

    final pixels = await tester.runAsync(() async {
      final image = await tester
          .renderObject<RenderRepaintBoundary>(find.byKey(boundary))
          .toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!;
    });
    Color at(int x, int y) {
      final value = pixels!.getUint32((y * 390 + x) * 4);
      return Color((value >> 8) | (value << 24));
    }

    const top = _top + 40;
    expect(at(195, top.toInt() - 10), red);
    expect(at(30, top.toInt() + 50), red);
    expect(at(195, top.toInt() + 110), red);
    expect(at(10, top.toInt() + 50), isNot(red));
  });

  testWidgets('a jump far down also collapses the large title', (tester) async {
    await _pump(tester, McPageScaffold(title: 'Courses', child: _rows(90)));
    tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .jumpTo(3000);
    await tester.pumpAndSettle();
    expect(_inlineTitleOpacity(tester), 1);
  });

  testWidgets('a refresh that ends does not read sizes during layout', (
    tester,
  ) async {
    await _pump(
      tester,
      McPageScaffold(
        title: 'Courses',
        onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
        child: const SizedBox(height: 100),
      ),
    );
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 300),
      1000,
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_inlineTitleOpacity(tester), 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('pulling down shows the spinner below the bar and refreshes', (
    tester,
  ) async {
    var refreshed = 0;
    await _pump(
      tester,
      McPageScaffold(
        title: 'Courses',
        onRefresh: () async {
          refreshed++;
          await Future<void>.delayed(const Duration(milliseconds: 300));
        },
        child: _rows(3),
      ),
    );
    final gesture = await tester.startGesture(const Offset(195, 300));
    for (var i = 0; i < 14; i++) {
      await gesture.moveBy(const Offset(0, 35));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(refreshed, 1);
    final spinner = tester.getRect(find.byType(CupertinoActivityIndicator));
    expect(spinner.top, greaterThan(_top + kToolbarHeight));
    expect(
      spinner.bottom,
      lessThan(
        tester
            .getTopLeft(
              find.descendant(
                of: find.byType(CustomScrollView),
                matching: find.text('Courses'),
              ),
            )
            .dy,
      ),
    );
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('plain text looks right in both kinds of app', (tester) async {
    const page = McPageScaffold(title: 'T', child: Text('body'));
    TextStyle style() => tester
        .widget<RichText>(
          find.descendant(
            of: find.text('body'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!;

    // Also checks that no Material strings are needed.
    await tester.pumpWidget(const CupertinoApp(home: page));
    expect(tester.takeException(), isNull);
    expect(style().fontSize, 17);

    // Not the red 48pt style that a MaterialApp has outside of a Material.
    await tester.pumpWidget(const MaterialApp(home: page));
    expect(style().fontSize, 14);
  });

  testWidgets('a custom leading replaces the back button', (tester) async {
    await _pump(
      tester,
      McPageScaffold(
        title: 'T',
        navigationBarStyle: McNavigationBarStyle.compact,
        leading: const Text('Close'),
        onBackPressed: () {},
        child: const SizedBox(),
      ),
    );
    expect(find.text('Close').hitTestable(), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.chevron_back), findsNothing);
    expect(tester.getCenter(find.text('T')).dx, closeTo(195, 1));
  });

  testWidgets('a page without title or actions has no bar', (tester) async {
    await _pump(tester, const McPageScaffold(child: Text('body')));
    expect(find.byType(McAppBar), findsNothing);
    expect(tester.getTopLeft(find.text('body')).dy, _top + 16);
  });

  testWidgets('the bottom bar stays above the keyboard', (tester) async {
    await _pump(
      tester,
      const McPageScaffold(
        bottomBar: SizedBox(height: 44, child: Text('Save')),
        child: SizedBox(height: 2000),
      ),
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(tester.getBottomLeft(find.text('Save')).dy, lessThan(544));
  });
}

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show ProgressiveBlur;
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A page that scrolls under a 59pt status bar.
Widget _statusBarPage({
  bool blur = true,
  bool reverse = false,
  bool scaffold = true,
  double listTop = 0,
  Widget Function(Widget list)? wrapList,
}) {
  final list = ListView(
    reverse: reverse,
    padding: EdgeInsets.zero,
    children: const [SizedBox(height: 3000)],
  );
  final body = Stack(
    children: [
      Positioned.fill(top: listTop, child: wrapList?.call(list) ?? list),
      if (blur)
        const Positioned(top: 0, left: 0, right: 0, child: McStatusBarBlur()),
    ],
  );
  return MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(padding: EdgeInsets.only(top: 59)),
      child: scaffold ? Scaffold(body: body) : body,
    ),
  );
}

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position;

/// Filters with the same key read the backdrop once; the others read it each.
int _backdropReads(WidgetTester tester) {
  final keys = tester.layers.whereType<BackdropFilterLayer>().map(
    (layer) => layer.backdropKey,
  );
  return keys.nonNulls.toSet().length + keys.where((key) => key == null).length;
}

/// Counts how often a position inside it is converted to the screen.
class _TransformCounter extends SingleChildRenderObjectWidget {
  const _TransformCounter({super.child});

  @override
  _RenderTransformCounter createRenderObject(BuildContext context) =>
      _RenderTransformCounter();
}

class _RenderTransformCounter extends RenderProxyBox {
  int count = 0;

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    count++;
    super.applyPaintTransform(child, transform);
  }
}

void main() {
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  testWidgets('show cupertino back button when route can pop', (
    WidgetTester tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: const Scaffold(appBar: McAppBar(title: 'Home')),
      ),
    );

    final backButton = find.byIcon(CupertinoIcons.chevron_back);
    expect(backButton, findsNothing);

    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(appBar: McAppBar(title: 'Details')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    expect(backButton, findsOneWidget);

    await tester.tap(backButton);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(backButton, findsNothing);
  });

  testWidgets('render frosted glass backdrop when translucent is true', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: McAppBar(title: 'Frosted'),
          body: SizedBox.expand(),
        ),
      ),
    );

    expect(find.byType(McFrostedBar), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    final McFrostedBar bar = tester.widget(find.byType(McFrostedBar));
    expect(bar.showBottomBorder, isFalse);
  });

  testWidgets('omit frosted glass when translucent is false', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: McAppBar(title: 'Plain', translucent: false),
          body: SizedBox.expand(),
        ),
      ),
    );

    expect(find.byType(McFrostedBar), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('status bar blur is absent until content scrolls under it', (
    tester,
  ) async {
    await tester.pumpWidget(_statusBarPage());
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(McStatusBarBlur)).height,
      59 + McStatusBarBlur.defaultExtraExtent,
    );
    expect(_backdropReads(tester), 0);

    _position(tester).jumpTo(200);
    await tester.pumpAndSettle();
    expect(_backdropReads(tester), inInclusiveRange(1, 2));

    _position(tester).jumpTo(0);
    await tester.pumpAndSettle();
    expect(_backdropReads(tester), 0);
  });

  testWidgets('status bar blur gets stronger towards the top', (tester) async {
    await tester.pumpWidget(_statusBarPage());
    _position(tester).jumpTo(200);
    await tester.pumpAndSettle();

    final filters = find.byType(BackdropFilter);
    final sigmas = [
      for (final filter in tester.widgetList<BackdropFilter>(filters))
        double.parse(
          RegExp(r'blur\(([\d.]+)').firstMatch('${filter.filter}')!.group(1)!,
        ),
    ];
    expect(sigmas.first, closeTo(10, 0.5));
    expect(sigmas.last, lessThan(2));
    // Filters that share a read do not blur each other, so they must tile.
    var bottom = 0.0;
    for (var i = 0; i < sigmas.length; i++) {
      if (i > 0) expect(sigmas[i], lessThan(sigmas[i - 1]));
      final rect = tester.getRect(filters.at(i));
      expect(rect.top, moreOrLessEquals(bottom));
      bottom = rect.bottom;
    }
    expect(bottom, 59 + McStatusBarBlur.defaultExtraExtent);
  });

  testWidgets('status bar blur fades in without an opacity layer', (
    tester,
  ) async {
    await tester.pumpWidget(_statusBarPage());
    await tester.pumpAndSettle();
    _position(tester).jumpTo(200);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));

    // The filters would read the empty buffer of the opacity layer.
    expect(_backdropReads(tester), inInclusiveRange(1, 2));
    expect(
      find.ancestor(
        of: find.byType(BackdropFilter),
        matching: find.descendant(
          of: find.byType(McStatusBarBlur),
          matching: find.byType(Opacity),
        ),
      ),
      findsNothing,
    );
  });

  for (final liquid in [false, true]) {
    final blur = liquid ? ProgressiveBlur : BackdropFilter;

    testWidgets('status bar blur stays on without a Scaffold, liquid=$liquid', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = liquid;
      await tester.pumpWidget(_statusBarPage(scaffold: false));
      await tester.pumpAndSettle();
      expect(find.byType(blur), findsWidgets);
    });

    testWidgets('status bar blur finds a scrolled page, liquid=$liquid', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = liquid;
      await tester.pumpWidget(_statusBarPage(blur: false));
      _position(tester).jumpTo(200);
      await tester.pumpAndSettle();
      await tester.pumpWidget(_statusBarPage());
      await tester.pumpAndSettle();
      expect(find.byType(blur), findsWidgets);
    });

    testWidgets('status bar blur follows a reversed list, liquid=$liquid', (
      tester,
    ) async {
      McGlassTheme.debugLiquidSupportedOverride = liquid;
      await tester.pumpWidget(_statusBarPage(reverse: true));
      await tester.pumpAndSettle();
      expect(find.byType(blur), findsWidgets);

      _position(tester).jumpTo(_position(tester).maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.byType(blur), findsNothing);
    });
  }

  testWidgets('a list below the status bar blur does not show it', (
    tester,
  ) async {
    await tester.pumpWidget(_statusBarPage(listTop: 200));
    _position(tester).jumpTo(200);
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('scrolling converts positions only when the edge may change', (
    tester,
  ) async {
    await tester.pumpWidget(
      _statusBarPage(wrapList: (list) => _TransformCounter(child: list)),
    );
    await tester.pumpAndSettle();
    final counter = tester.renderObject<_RenderTransformCounter>(
      find.byType(_TransformCounter),
    );

    counter.count = 0;
    _position(tester).jumpTo(200);
    expect(counter.count, greaterThan(0));
    await tester.pumpAndSettle();

    counter.count = 0;
    _position(tester).jumpTo(300);
    expect(counter.count, 0);
  });

  testWidgets('hide progressive blur when top padding is zero', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(padding: EdgeInsets.zero),
          child: Scaffold(body: McStatusBarBlur()),
        ),
      ),
    );

    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('renders a custom title widget', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: McAppBar(titleWidget: Text('自定义'))),
      ),
    );

    expect(find.text('自定义'), findsOneWidget);
  });

  testWidgets('a solid background color replaces the frosted bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: McAppBar(title: 'Solid', backgroundColor: Color(0xFF112233)),
        ),
      ),
    );

    expect(find.byType(McFrostedBar), findsNothing);
    expect(
      tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
      const Color(0xFF112233),
    );
  });

  testWidgets('showBackButton and onBackPressed control the back button', (
    tester,
  ) async {
    var pressed = 0;
    Widget page(McAppBar bar) => MaterialApp(home: Scaffold(appBar: bar));
    final back = find.byIcon(CupertinoIcons.chevron_back);

    await tester.pumpWidget(page(McAppBar(onBackPressed: () => pressed++)));
    await tester.tap(back);
    expect(pressed, 1);

    await tester.pumpWidget(
      page(McAppBar(onBackPressed: () => pressed++, showBackButton: false)),
    );
    expect(back, findsNothing);
  });

  testWidgets('a main page title lines up with McPageHeader', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: McAppBar(title: 'Bar', isMainPage: true),
          body: McPageHeader(title: 'Header'),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Bar')).dx,
      tester.getTopLeft(find.text('Header')).dx,
    );
  });
}

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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

  testWidgets('render progressive blur when top padding is positive', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(padding: EdgeInsets.only(top: 59)),
          child: Scaffold(
            body: Stack(
              children: [
                SizedBox.expand(),
                Positioned(top: 0, left: 0, right: 0, child: McStatusBarBlur()),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byType(McStatusBarBlur), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNWidgets(5));
    expect(
      find.descendant(
        of: find.byType(McStatusBarBlur),
        matching: find.byType(IgnorePointer),
      ),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byType(McStatusBarBlur)).height,
      59 + McStatusBarBlur.defaultExtraExtent,
    );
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

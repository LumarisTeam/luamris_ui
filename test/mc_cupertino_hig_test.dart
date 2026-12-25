import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(
  Widget child, {
  Size size = const Size(390, 844),
  bool disableAnimations = false,
}) {
  return MediaQuery(
    data: MediaQueryData(size: size, disableAnimations: disableAnimations),
    child: MaterialApp(
      theme: McThemeData.materialTheme(McColors.light),
      home: child,
    ),
  );
}

void main() {
  group('P0: McMotion Apple physics helpers', () {
    test('project matches Apple exponential deceleration formula', () {
      // (1000 / 1000) * 0.998 / (1 - 0.998) = 499.0
      expect(McMotion.project(1000), closeTo(499.0, 0.01));
      expect(McMotion.project(-1000), closeTo(-499.0, 0.01));
      expect(McMotion.project(0), 0.0);
    });

    test('rubberBand applies progressive resistance and preserves sign', () {
      final small = McMotion.rubberBand(20, 200);
      final large = McMotion.rubberBand(200, 200);
      expect(small, greaterThan(0));
      expect(small, lessThan(20));
      expect(large, greaterThan(small));
      expect(large, lessThan(200));
      expect(
        McMotion.rubberBand(-50, 200),
        closeTo(-McMotion.rubberBand(50, 200), 1e-9),
      );
    });

    test('Apple curve and duration constants match HIG specs', () {
      expect(McMotion.applePageDuration, const Duration(milliseconds: 500));
      expect(McMotion.appleSheetDuration, const Duration(milliseconds: 500));
      expect(McMotion.appleModalDuration, const Duration(milliseconds: 335));
      expect(McMotion.applePageCurve, Curves.fastEaseInToSlowEaseOut);
      expect(McMotion.appleParallaxCurve, Curves.linearToEaseOut);
      expect(McMotion.appleParallaxReverseCurve, Curves.easeInToLinear);
    });
  });

  group('P0: McSpacing, McTextStyles, McListTile, McCard, McButton', () {
    testWidgets('McListTile enforces 44pt/48pt HIG minimum touch height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Column(
              children: const [
                McListTile(key: Key('single'), title: Text('Single')),
                McListTile(
                  key: Key('sub'),
                  title: Text('With Sub'),
                  subtitle: Text('Sub'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('single'))).height,
        greaterThanOrEqualTo(44),
      );
      expect(
        tester.getSize(find.byKey(const Key('sub'))).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('McButton supports small, medium, and large HIG presets', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Column(
              children: [
                McButton.primary(
                  key: const Key('sm'),
                  size: McButtonSize.small,
                  onPressed: () {},
                  child: const Text('S'),
                ),
                McButton.primary(
                  key: const Key('md'),
                  size: McButtonSize.medium,
                  onPressed: () {},
                  child: const Text('M'),
                ),
                McButton.primary(
                  key: const Key('lg'),
                  size: McButtonSize.large,
                  onPressed: () {},
                  child: const Text('L'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const Key('sm'))).height,
        greaterThanOrEqualTo(28),
      );
      expect(
        tester.getSize(find.byKey(const Key('md'))).height,
        greaterThanOrEqualTo(32),
      );
      expect(
        tester.getSize(find.byKey(const Key('lg'))).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('McTextStyles exposes HIG optical typography scale', (
      tester,
    ) async {
      late TextStyle largeTitle;
      late TextStyle navTitle;
      late TextStyle tabLabel;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) {
              largeTitle = McTextStyles.largeTitle(context);
              navTitle = McTextStyles.navTitle(context);
              tabLabel = McTextStyles.tabLabel(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(largeTitle.fontSize, 34);
      expect(navTitle.fontSize, 17);
      expect(navTitle.letterSpacing, -0.41);
      expect(tabLabel.fontSize, 10);
    });
  });

  group('P1: McPageRoute, showMcSheet, McPageScaffold', () {
    testWidgets('McPageRoute pushes and degrades cleanly with reduceMotion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          disableAnimations: true,
          Builder(
            builder: (context) => McButton.primary(
              onPressed: () {
                Navigator.of(context).push(
                  McPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('Next Page')),
                  ),
                );
              },
              child: const Text('Go'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(find.text('Next Page'), findsOneWidget);
    });

    testWidgets('showMcSheet opens stacked CupertinoSheetRoute on phones', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          size: const Size(390, 844),
          Builder(
            builder: (context) => McButton.primary(
              onPressed: () => showMcSheet<void>(
                context: context,
                builder: (_) => const CupertinoPageScaffold(
                  child: Center(child: Text('Phone Sheet')),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Phone Sheet'), findsOneWidget);
    });

    testWidgets('showMcSheet opens centered modal window on desktop', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          size: const Size(1280, 800),
          Builder(
            builder: (context) => McButton.primary(
              onPressed: () => showMcSheet<void>(
                context: context,
                builder: (_) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Desktop Sheet'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Desktop Sheet'), findsOneWidget);
    });

    testWidgets(
      'McPageScaffold renders refresh control and embedded search bar',
      (tester) async {
        var cancelled = false;
        await tester.pumpWidget(
          _wrap(
            McPageScaffold(
              title: 'Settings',
              onRefresh: () async {},
              searchConfig: McPageSearchConfig(
                placeholder: 'Search settings',
                cancelText: 'Cancel',
                onCancel: () => cancelled = true,
              ),
              child: const Text('Content'),
            ),
          ),
        );

        expect(
          find.byType(CupertinoSliverRefreshControl, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.byType(CupertinoSearchTextField), findsOneWidget);

        await tester.tap(find.byType(CupertinoSearchTextField));
        await tester.pumpAndSettle();
        expect(find.text('Cancel'), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(cancelled, isTrue);
      },
    );
  });

  group('P2: McSegmentedControl, McContextMenu, McAdaptiveNavigationShell', () {
    testWidgets('McSegmentedControl updates selection on tap', (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Center(
                child: McSegmentedControl<int>(
                  groupValue: selected,
                  onValueChanged: (v) {
                    if (v != null) setState(() => selected = v);
                  },
                  children: const {0: Text('Day'), 1: Text('Week')},
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(selected, 1);
    });

    for (final width in [320.0, 390.0]) {
      testWidgets(
        'McContextMenu keeps full-width preview visible at $width pt',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          var triggered = false;
          await tester.pumpWidget(
            _wrap(
              Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 200),
                      McContextMenu(
                        actions: [
                          McContextMenuAction(
                            label: 'Delete',
                            isDestructive: true,
                            onPressed: () => triggered = true,
                          ),
                          McContextMenuAction(label: 'Copy', onPressed: () {}),
                        ],
                        child: const McCard.flat(
                          child: Row(
                            children: [
                              Expanded(child: Text('Preview content')),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              size: Size(width, 844),
            ),
          );
          final source = tester.getRect(find.byType(McCard));
          final gesture = await tester.startGesture(source.center);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 900));
          await tester.pumpAndSettle();
          await gesture.up();
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Copy').hitTestable(), findsOneWidget);
          expect(find.text('Preview content').hitTestable(), findsNothing);
          final previewBox = find.byType(FittedBox).hitTestable();
          expect(previewBox, findsOneWidget);
          final preview = tester.getRect(
            find.descendant(of: previewBox, matching: find.byType(McCard)),
          );
          expect(preview.width, lessThanOrEqualTo(source.width + 0.1));
          expect(preview.left, greaterThanOrEqualTo(0));
          expect(preview.right, lessThanOrEqualTo(width));
          expect(
            tester.getTopLeft(find.text('Delete')).dy,
            greaterThan(tester.getTopLeft(find.text('Copy')).dy),
          );

          await tester.tapAt(const Offset(10, 100));
          await tester.pumpAndSettle();
          expect(triggered, isFalse);
          expect(find.text('Copy'), findsNothing);
          expect(tester.getRect(find.byType(McCard)), source);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('McContextMenu blocks child tap while preview is open', (
      tester,
    ) async {
      var cardTapped = 0;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 140,
                height: 80,
                child: McContextMenu(
                  actions: [
                    McContextMenuAction(label: 'Settings', onPressed: () {}),
                  ],
                  child: McCard.elevated(
                    onPressed: () => cardTapped++,
                    child: const Center(child: Text('Action')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Action')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(cardTapped, 0);

      await tester.tap(find.text('Action').last, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(cardTapped, 0);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsNothing);

      await tester.tap(find.text('Action'));
      await tester.pumpAndSettle();
      expect(cardTapped, 1);
    });

    testWidgets('McContextMenu opens anchored actions on secondary tap', (
      tester,
    ) async {
      var triggered = false;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Center(
              child: McContextMenu(
                actions: [
                  McContextMenuAction(
                    label: 'Delete',
                    icon: CupertinoIcons.trash,
                    isDestructive: true,
                    onPressed: () => triggered = true,
                  ),
                ],
                child: const SizedBox(
                  width: 120,
                  height: 60,
                  child: Center(child: Text('Card')),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CupertinoContextMenu), findsOneWidget);
      await tester.tap(find.text('Card'), buttons: 2);
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      expect(find.byType(CupertinoActionSheet), findsNothing);
      final menuRect = tester.getRect(find.byType(CupertinoPopupSurface));
      expect(menuRect.left, closeTo(400, 1));
      expect(menuRect.top, closeTo(300, 1));

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(triggered, isTrue);
    });

    testWidgets(
      'McAdaptiveNavigationShell switches between TabBar and SidebarShell',
      (tester) async {
        const destinations = [
          McSidebarDestination(icon: CupertinoIcons.house, label: 'Home'),
          McSidebarDestination(
            icon: CupertinoIcons.calendar,
            label: 'Schedule',
          ),
        ];
        const pages = [
          Center(child: Text('Home Page')),
          Center(child: Text('Schedule Page')),
        ];

        var selected = 0;
        Widget buildShell(Size size) => _wrap(
          size: size,
          StatefulBuilder(
            builder: (context, setState) => McAdaptiveNavigationShell(
              destinations: destinations,
              selectedIndex: selected,
              onDestinationSelected: (i) => setState(() => selected = i),
              pages: pages,
            ),
          ),
        );

        // Compact (Phone) -> CupertinoTabBar
        await tester.pumpWidget(buildShell(const Size(390, 844)));
        expect(find.byType(CupertinoTabBar), findsOneWidget);
        expect(find.byType(McSidebarShell), findsNothing);
        await tester.tap(find.text('Schedule'));
        await tester.pumpAndSettle();
        expect(selected, 1);

        // Regular (Tablet/Desktop) -> McSidebarShell
        await tester.pumpWidget(buildShell(const Size(1024, 768)));
        expect(find.byType(McSidebarShell), findsOneWidget);
        expect(find.byType(CupertinoTabBar), findsNothing);
      },
    );
  });
}

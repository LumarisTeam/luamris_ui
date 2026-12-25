import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:luamris_ui/src/widgets/mc_section_rows.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'McEventTile renders accent bar, metadata rows, and taps without ripple',
    (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: McThemeData.materialTheme(McColors.light),
          home: Scaffold(
            body: McCard.groupedList(
              children: [
                McEventTile(
                  accentBarKey: const Key('bar'),
                  accentColor: CupertinoColors.activeBlue,
                  title: '高等数学',
                  metaRows: const [
                    [
                      McEventMeta(
                        icon: CupertinoIcons.clock,
                        label: '08:00-09:40',
                      ),
                    ],
                    [
                      McEventMeta(
                        icon: CupertinoIcons.placemark,
                        label: '教A-201',
                      ),
                      McEventMeta(
                        icon: CupertinoIcons.calendar,
                        label: '座位 12',
                      ),
                    ],
                  ],
                  onTap: () => tapped = true,
                ),
                const McEventTile(
                  accentColor: CupertinoColors.activeOrange,
                  title: '大学物理',
                  metaRows: [
                    [
                      McEventMeta(
                        icon: CupertinoIcons.clock,
                        label: '10:00-11:40',
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('bar')), findsOneWidget);
      expect(find.text('高等数学'), findsOneWidget);
      expect(find.text('08:00-09:40'), findsOneWidget);
      expect(find.text('教A-201'), findsOneWidget);
      expect(find.text('座位 12'), findsOneWidget);
      expect(find.byType(InkWell), findsNothing);

      final rows = tester.allRenderObjects
          .whereType<RenderMcSectionRows>()
          .toSet()
          .single;
      expect(
        rows.localToGlobal(rows.separators.single.topLeft).dx,
        tester.getTopLeft(find.text('高等数学')).dx,
      );

      await tester.tap(find.text('高等数学'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    },
  );
}

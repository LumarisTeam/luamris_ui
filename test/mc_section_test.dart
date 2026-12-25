import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoTextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:luamris_ui/src/widgets/mc_section_rows.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      theme: McThemeData.materialTheme(McColors.light),
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    );

/// Separators in global coordinates.
List<Rect> _separators(WidgetTester tester) {
  // Every element above a render object reports it, hence the set.
  final rows = tester.allRenderObjects
      .whereType<RenderMcSectionRows>()
      .toSet()
      .single;
  final origin = rows.localToGlobal(Offset.zero);
  return [for (final rect in rows.separators) rect.shift(origin)];
}

Widget _icon(double size) => SizedBox.square(dimension: size);

void main() {
  testWidgets('separators start at the text of the row above', (tester) async {
    await tester.pumpWidget(
      _app(
        McSection(
          children: [
            McListTile(leading: _icon(20), title: const Text('A')),
            McListTile(leading: _icon(36), title: const Text('B')),
            const McListTile(title: Text('C')),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  _icon(50),
                  const McSeparatorAnchor(child: Text('D')),
                ],
              ),
            ),
            const Padding(padding: EdgeInsets.all(16), child: Text('E')),
            const McListTile(title: Text('F')),
          ],
        ),
      ),
    );

    final lines = _separators(tester);
    final card = tester.getRect(find.byType(McSection));
    expect(lines, hasLength(5));
    for (final (i, text) in ['A', 'B', 'C', 'D'].indexed) {
      expect(lines[i].left, tester.getTopLeft(find.text(text)).dx);
      expect(lines[i].right, card.right - 16);
    }
    // Without an anchor the separator starts at the default inset.
    expect(lines[4].left, card.left + 16);
  });

  testWidgets('separators are mirrored in right-to-left layouts', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        direction: TextDirection.rtl,
        McSection(
          children: [
            McListTile(leading: _icon(20), title: const Text('A')),
            const McListTile(title: Text('B')),
          ],
        ),
      ),
    );

    final line = _separators(tester).single;
    expect(line.right, tester.getTopRight(find.text('A')).dx);
    expect(line.left, tester.getTopLeft(find.byType(McSection)).dx + 16);
  });

  testWidgets('hidden rows leave no separator', (tester) async {
    await tester.pumpWidget(
      _app(
        const McSection(
          children: [
            SizedBox.shrink(),
            McListTile(title: Text('A')),
            SizedBox.shrink(),
            McListTile(title: Text('B')),
            SizedBox.shrink(),
          ],
        ),
      ),
    );

    expect(_separators(tester), hasLength(1));
  });

  testWidgets('a sliding row does not move its separator', (tester) async {
    await tester.pumpWidget(
      _app(
        McSection(
          children: [
            Transform.translate(
              offset: const Offset(40, 0),
              child: const McListTile(title: Text('A')),
            ),
            const McListTile(title: Text('B')),
          ],
        ),
      ),
    );

    expect(
      _separators(tester).single.left,
      tester.getTopLeft(find.byType(McSection)).dx + 16,
    );
  });

  testWidgets('dividerIndent overrides the text start', (tester) async {
    await tester.pumpWidget(
      _app(
        McSection(
          dividerIndent: 5,
          children: [
            McListTile(leading: _icon(20), title: const Text('A')),
            const McListTile(title: Text('B')),
          ],
        ),
      ),
    );

    expect(
      _separators(tester).single.left,
      tester.getTopLeft(find.byType(McSection)).dx + 5,
    );
  });

  testWidgets('header, action and rows share the same edges', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        McSection(
          header: const Text('配置'),
          trailing: McSectionAction(
            icon: CupertinoIcons.arrow_2_circlepath,
            label: '刷新',
            onPressed: () => taps++,
          ),
          footer: const Text('说明'),
          children: const [
            McListTile(title: Text('A')),
            McListTile(title: Text('B')),
          ],
        ),
      ),
    );

    final rowText = tester.getTopLeft(find.text('A')).dx;
    expect(tester.getTopLeft(find.text('配置')).dx, rowText);
    expect(tester.getTopLeft(find.text('说明')).dx, rowText);
    expect(
      tester.getTopRight(find.byIcon(CupertinoIcons.arrow_2_circlepath)).dx,
      _separators(tester).single.right,
    );

    final action = find.byType(McSectionAction);
    expect(tester.getSize(action).shortestSide, greaterThanOrEqualTo(44));
    await tester.tap(action);
    expect(taps, 1);
  });

  testWidgets('an action is labelled, and busy or disabled ones ignore taps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    Widget action({bool loading = false, bool enabled = true}) => _app(
      McSectionHeader(
        title: const Text('T'),
        trailing: McSectionAction(
          icon: CupertinoIcons.refresh,
          label: '刷新',
          loading: loading,
          onPressed: enabled ? () => taps++ : null,
        ),
      ),
    );

    await tester.pumpWidget(action());
    expect(
      tester.getSemantics(find.bySemanticsLabel('刷新')),
      isSemantics(
        label: '刷新',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );

    await tester.pumpWidget(action(loading: true));
    await tester.tap(find.byType(McSectionAction));
    await tester.pumpWidget(action(enabled: false));
    await tester.tap(find.byType(McSectionAction));
    expect(taps, 0);
    semantics.dispose();
  });

  testWidgets('a long header wraps instead of pushing the action out', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        McSectionHeader(
          title: Text('Sehr lange Überschrift ' * 8),
          trailing: McSectionAction(label: 'Bearbeiten', onPressed: () {}),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(McSectionHeader)).height,
      greaterThan(44),
    );
  });

  testWidgets('McCard.groupedList and McFormSection use the same rows', (
    tester,
  ) async {
    for (final section in [
      McCard.groupedList(
        children: [
          McListTile(leading: _icon(24), title: const Text('A')),
          const McListTile(title: Text('B')),
        ],
      ),
      McFormSection(
        header: const Text('H'),
        children: [
          McListTile(leading: _icon(24), title: const Text('A')),
          const McListTile(title: Text('B')),
        ],
      ),
    ]) {
      await tester.pumpWidget(_app(section));
      expect(
        _separators(tester).single.left,
        tester.getTopLeft(find.text('A')).dx,
      );
    }
  });

  testWidgets('in a list, title and action stay separate for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              McSection(
                header: const Text('考试'),
                trailing: McSectionAction(
                  icon: CupertinoIcons.refresh,
                  label: '刷新',
                  onPressed: () => taps++,
                ),
                children: const [McListTile(title: Text('空'))],
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('考试')),
      isSemantics(label: '考试', isHeader: true, isButton: false),
    );
    final action = tester.getSemantics(find.bySemanticsLabel('刷新'));
    expect(
      action,
      isSemantics(
        label: '刷新',
        isButton: true,
        isHeader: false,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('a text action fits next to the title on a narrow screen', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(3),
          ),
          child: Scaffold(
            body: McSectionHeader(
              title: const Text('Prüfungen'),
              trailing: McSectionAction(label: 'Обновить', onPressed: () {}),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(McSectionAction)).right,
      lessThanOrEqualTo(304),
    );
  });

  testWidgets('separators of form fields start at their text', (tester) async {
    await tester.pumpWidget(
      _app(
        const McFormSection(
          children: [
            McField.text(
              placeholder: '用户名',
              prefix: Icon(CupertinoIcons.person),
            ),
            McField.text(placeholder: '密码'),
          ],
        ),
      ),
    );

    expect(
      _separators(tester).single.left,
      tester.getTopLeft(find.byType(CupertinoTextField).first).dx,
    );
  });

  testWidgets('a sliver section builds lazily and separates its rows', (
    tester,
  ) async {
    var built = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: McSliverSection(
                  itemCount: 500,
                  itemBuilder: (_, index) {
                    built++;
                    return McListTile(
                      leading: _icon(20),
                      title: Text('Row $index'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(built, lessThan(60));
    final row = tester.renderObject<RenderMcSeparatedRow>(
      find.byType(McSeparatedRow).first,
    );
    expect(
      row.localToGlobal(row.separator!.topLeft).dx,
      tester.getTopLeft(find.text('Row 0')).dx,
    );

    await tester.scrollUntilVisible(find.text('Row 499'), 4000);
    final last = tester.renderObject<RenderMcSeparatedRow>(
      find.ancestor(
        of: find.text('Row 499'),
        matching: find.byType(McSeparatedRow),
      ),
    );
    expect(last.separator, isNull);
  });

  testWidgets('a row keeps its state when rows are added below it', (
    tester,
  ) async {
    Widget list(int count) => MaterialApp(
      home: Scaffold(
        body: CustomScrollView(
          slivers: [
            McSliverSection(
              itemCount: count,
              itemBuilder: (_, index) => McField.text(key: ValueKey(index)),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(list(1));
    await tester.enterText(find.byType(CupertinoTextField), 'typed');
    await tester.pumpWidget(list(2));
    expect(find.text('typed'), findsOneWidget);
  });

  testWidgets('a long trailing value wraps at large text sizes', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      _app(
        const McSection(
          children: [
            McListTile(
              title: Text('Title'),
              trailing: Text('a rather long value'),
            ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('Title')).width, greaterThan(60));
  });
}

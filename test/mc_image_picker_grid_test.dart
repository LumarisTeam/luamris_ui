import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(
  Widget child, {
  bool cupertino = false,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) {
  Widget builder(BuildContext context, Widget? page) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
    child: McThemeData.wrap(
      child: Directionality(textDirection: direction, child: page!),
    ),
  );
  final body = Align(alignment: Alignment.topCenter, child: child);
  return cupertino
      ? CupertinoApp(
          theme: CupertinoThemeData(brightness: brightness),
          builder: builder,
          home: CupertinoPageScaffold(child: body),
        )
      : MaterialApp(
          theme: McThemeData.materialTheme(
            brightness == Brightness.dark ? McColors.dark : McColors.light,
          ),
          builder: builder,
          home: Scaffold(body: body),
        );
}

McImagePickerGrid _grid(
  List<ImageProvider> images, {
  int maxCount = 4,
  VoidCallback? onAdd,
  ValueChanged<int>? onRemove,
  ValueChanged<int>? onTap,
  double tileSize = 88,
  bool enabled = true,
}) => McImagePickerGrid(
  images: images,
  maxCount: maxCount,
  onAdd: onAdd ?? () {},
  onRemove: onRemove ?? (_) {},
  onTap: onTap,
  tileSize: tileSize,
  addLabel: '添加图片',
  addSemanticLabel: 'Add image',
  removeSemanticLabel: 'Remove image',
  enabled: enabled,
);

Future<MemoryImage> _photo(WidgetTester tester, int width, int height) async {
  final bytes = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(const Color(0xFF3366CC), BlendMode.src);
    final image = await recorder.endRecording().toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return MemoryImage(bytes!);
}

/// Lets real image decoding finish.
Future<void> _decode(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

List<ui.Image?> _decoded(WidgetTester tester) => [
  for (final raw in tester.widgetList<RawImage>(find.byType(RawImage)))
    raw.image,
];

void main() {
  setUp(() => PaintingBinding.instance.imageCache.clear());
  tearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  for (final (name, width, height, expected) in const [
    ('12 megapixel photo', 4032, 3024, Size(352, 264)),
    ('portrait', 1000, 2000, Size(264, 528)),
    ('panorama', 6000, 600, Size(2640, 264)),
    ('small image', 100, 50, Size(100, 50)),
    ('low panorama', 1200, 100, Size(1200, 100)),
  ]) {
    testWidgets('decodes a $name at tile size', (tester) async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final photo = await _photo(tester, width, height);
      await tester.pumpWidget(_app(_grid([photo])));
      await _decode(tester);
      final image = _decoded(tester).single!;
      expect(Size(image.width.toDouble(), image.height.toDouble()), expected);
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.cover);
    });
  }

  testWidgets('keeps a ResizeImage and its size', (tester) async {
    final photo = ResizeImage(await _photo(tester, 400, 200), width: 40);
    await tester.pumpWidget(_app(_grid([photo])));
    expect(tester.widget<Image>(find.byType(Image)).image, same(photo));
    await _decode(tester);
    expect(_decoded(tester).single!.width, 40);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not share its cache entry with the app', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final photo = await _photo(tester, 400, 200);
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _grid([photo]),
            Image(image: ResizeImage(photo, width: 88, height: 88)),
          ],
        ),
      ),
    );
    await _decode(tester);
    expect(_decoded(tester).map((image) => image!.width), [176, 88]);
  });

  testWidgets('removing from the middle keeps the other pictures', (
    tester,
  ) async {
    final photos = [
      for (var i = 1; i <= 3; i++) await _photo(tester, 20 * i, 20 * i),
    ];
    // New but equal providers on every build, and one image picked twice.
    List<ImageProvider> providers() => [
      for (final photo in photos) MemoryImage(photo.bytes),
      MemoryImage(photos.last.bytes),
    ];
    final removed = <int>[];
    await tester.pumpWidget(
      _app(_grid(providers(), maxCount: 9, onRemove: removed.add)),
    );
    await _decode(tester);
    expect(_decoded(tester).map((image) => image!.width), [20, 40, 60, 60]);
    final states = tester.stateList(find.byType(Image)).toList();

    await tester.tapAt(
      tester.getTopRight(find.byType(Image).at(1)) + const Offset(-10, 10),
    );
    expect(removed, [1]);
    photos.removeAt(1);
    await tester.pumpWidget(
      _app(_grid(providers(), maxCount: 9, onRemove: removed.add)),
    );
    // In the very same frame, without decoding again.
    expect(_decoded(tester).map((image) => image?.width), [20, 60, 60]);
    expect(tester.stateList(find.byType(Image)), [
      states[0],
      states[2],
      states[3],
    ]);
  });

  for (final direction in TextDirection.values) {
    testWidgets('the 44pt remove target does not tap the image, $direction', (
      tester,
    ) async {
      final photo = await _photo(tester, 20, 20);
      final removed = <int>[];
      final tapped = <int>[];
      await tester.pumpWidget(
        _app(
          direction: direction,
          _grid([photo], onRemove: removed.add, onTap: tapped.add),
        ),
      );
      final tile = tester.getRect(find.byType(Image));
      final badge = tester.getRect(
        find
            .ancestor(
              of: find.byIcon(CupertinoIcons.xmark),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(badge.width, lessThan(28));
      // The inner corner of the 44pt target.
      final rtl = direction == TextDirection.rtl;
      final corner = rtl ? tile.topLeft : tile.topRight;
      final inwards = rtl ? 1.0 : -1.0;
      expect((badge.topLeft & badge.size).center.dx - corner.dx, 15 * inwards);
      await tester.tapAt(corner + Offset(43 * inwards, 43));
      await tester.tapAt(corner + Offset(1 * inwards, 1));
      expect(removed, [0, 0]);
      expect(tapped, isEmpty);
      await tester.tapAt(corner + Offset(46 * inwards, 46));
      expect(removed, [0, 0]);
      expect(tapped, [0]);
    });
  }

  testWidgets('a broken image shows a placeholder and can be removed', (
    tester,
  ) async {
    final removed = <int>[];
    await tester.pumpWidget(
      _app(
        _grid([
          MemoryImage(Uint8List.fromList([1, 2, 3])),
        ], onRemove: removed.add),
      ),
    );
    await _decode(tester);
    expect(find.byIcon(CupertinoIcons.photo), findsOneWidget);
    await tester.tap(find.byIcon(CupertinoIcons.xmark));
    expect(removed, [0]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('labels every button and activates them', (tester) async {
    final handle = tester.ensureSemantics();
    final photos = [await _photo(tester, 20, 20), await _photo(tester, 30, 30)];
    final log = <String>[];
    Widget grid({bool enabled = true}) => _app(
      _grid(
        photos,
        enabled: enabled,
        onAdd: () => log.add('add'),
        onRemove: (i) => log.add('remove $i'),
        onTap: (i) => log.add('tap $i'),
      ),
    );
    await tester.pumpWidget(grid());
    for (final label in ['Remove image 1', 'Remove image 2', 'Add image']) {
      final node = find.semantics.byLabel(label);
      expect(
        node.evaluate().single,
        isSemantics(label: label, isButton: true, hasTapAction: true),
      );
      tester.semantics.tap(node);
    }
    expect(
      find.semantics.byLabel('2').evaluate().single,
      isSemantics(label: '2', isImage: true, isButton: true),
    );
    tester.semantics.tap(find.semantics.byLabel('2'));
    expect(log, ['remove 0', 'remove 1', 'add', 'tap 1']);
    expect(find.semantics.byLabel('添加图片'), findsNothing);

    log.clear();
    await tester.pumpWidget(grid(enabled: false));
    expect(find.byIcon(CupertinoIcons.xmark), findsNothing);
    expect(
      find.semantics.byLabel('Add image').evaluate().single,
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    await tester.tap(find.byIcon(CupertinoIcons.plus));
    await tester.tapAt(tester.getCenter(find.byType(Image).first));
    expect(log, ['tap 0']);
    handle.dispose();
  });

  testWidgets('the keyboard reaches remove and add', (tester) async {
    final photo = await _photo(tester, 20, 20);
    final log = <String>[];
    await tester.pumpWidget(
      _app(
        _grid(
          [photo],
          onAdd: () => log.add('add'),
          onRemove: (i) => log.add('remove $i'),
        ),
      ),
    );
    for (var i = 0; i < 2; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    }
    expect(log, ['remove 0', 'add']);
  });

  testWidgets('the focus border is drawn over the image', (tester) async {
    final photo = await _photo(tester, 20, 20);
    await tester.pumpWidget(_app(_grid([photo], onTap: (_) {})));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final borders = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where(
          (box) => switch (box.decoration) {
            BoxDecoration(border: Border(top: BorderSide(width: 2))) => true,
            _ => false,
          },
        );
    expect(borders.single.position, DecorationPosition.foreground);
  });

  testWidgets('the add tile goes away at maxCount', (tester) async {
    final photo = await _photo(tester, 20, 20);
    await tester.pumpWidget(_app(_grid([photo], maxCount: 2)));
    expect(find.byIcon(CupertinoIcons.plus), findsOneWidget);
    await tester.pumpWidget(_app(_grid([photo, photo], maxCount: 2)));
    expect(find.byIcon(CupertinoIcons.plus), findsNothing);
  });

  for (final liquid in [true, false]) {
    for (final brightness in Brightness.values) {
      testWidgets('fits 320pt at scale 2, liquid: $liquid, $brightness', (
        tester,
      ) async {
        McGlassTheme.debugLiquidSupportedOverride = liquid;
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final photo = await _photo(tester, 20, 20);
        for (final size in [88.0, 44.0]) {
          await tester.pumpWidget(
            _app(
              cupertino: liquid,
              scale: 2,
              brightness: brightness,
              _grid([photo, photo, photo], tileSize: size),
            ),
          );
          expect(tester.takeException(), isNull);
          final add = tester.getRect(find.text('添加图片'));
          expect(add.right, lessThanOrEqualTo(320));
          expect(tester.getSize(find.byType(Image).first), Size.square(size));
        }
      });
    }
  }
}

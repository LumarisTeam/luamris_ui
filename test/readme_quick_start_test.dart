import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

// The two apps below are copied from the quick start in docs/getting-started.md.

class MyCupertinoApp extends StatefulWidget {
  const MyCupertinoApp({super.key});

  @override
  State<MyCupertinoApp> createState() => _MyCupertinoAppState();
}

class _MyCupertinoAppState extends State<MyCupertinoApp> {
  Brightness? _brightness; // null 表示跟随系统

  void _toggleTheme() {
    final current = _brightness ?? MediaQuery.platformBrightnessOf(context);
    setState(() {
      _brightness = current == Brightness.dark
          ? Brightness.light
          : Brightness.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      theme: CupertinoThemeData(brightness: _brightness), // ← 切换亮 / 暗
      builder: (context, child) => McThemeData.wrap(child: child!), // ← 注入主题
      home: McPageScaffold(
        title: '我的课表',
        child: McButton.primary(
          onPressed: _toggleTheme,
          child: const Text('切换深浅色'),
        ),
      ),
    );
  }
}

class MyMaterialApp extends StatefulWidget {
  const MyMaterialApp({super.key});

  @override
  State<MyMaterialApp> createState() => _MyMaterialAppState();
}

class _MyMaterialAppState extends State<MyMaterialApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    final isDark = switch (_themeMode) {
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      ThemeMode.light => false,
      ThemeMode.dark => true,
    };
    setState(() => _themeMode = isDark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: McThemeData.materialTheme(McColors.light), // ← 浅色主题
      darkTheme: McThemeData.materialTheme(McColors.dark), // ← 深色主题
      themeMode: _themeMode, // ← 切换亮 / 暗
      home: McPageScaffold(
        title: '我的课表',
        child: McButton.primary(
          onPressed: _toggleTheme,
          child: const Text('切换深浅色'),
        ),
      ),
    );
  }
}

void main() {
  for (final app in const [MyCupertinoApp(), MyMaterialApp()]) {
    testWidgets('${app.runtimeType} switches between light and dark', (
      tester,
    ) async {
      await tester.pumpWidget(app);
      final button = find.text('切换深浅色');
      McColors colors() => tester.element(button).mc.colors;
      Color? background() =>
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;

      for (final expected in [McColors.light, McColors.dark, McColors.light]) {
        expect(colors().brightness, expected.brightness);
        expect(background(), expected.groupedBackground);
        await tester.tap(button);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }

  test('docs/getting-started.md contains the same code', () {
    final quickStart = File('docs/getting-started.md')
        .readAsStringSync()
        .split('## 快速上手')
        .last
        .split('### 页面示例')
        .first;
    final here = File('test/readme_quick_start_test.dart').readAsStringSync();
    final apps = RegExp(
      r'```dart\n.*?\n(class .*?)```',
      dotAll: true,
    ).allMatches(quickStart).map((match) => match.group(1)!).toList();
    expect(apps, hasLength(2));
    for (final app in apps) {
      expect(here, contains(app));
    }
  });
}

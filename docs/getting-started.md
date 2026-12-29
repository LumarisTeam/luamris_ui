# 快速上手与主题配置

> 返回 [README](../README.md) · 其它文档：[组件文档](components.md) · [液态玻璃与动效](glass-and-motion.md) · [导航与布局](navigation-and-layout.md) · [设计令牌](design-tokens.md)

---

## 目录

- [安装](#安装)
- [快速上手](#快速上手)
  - [Cupertino 应用（推荐 iOS 风格）](#cupertino-应用推荐-ios-风格)
  - [Material 应用](#material-应用)
  - [页面示例](#页面示例)
- [设计理念](#设计理念)
- [主题切换](#主题切换)
- [示例应用](#示例应用)

---

## 安装

```yaml
# pubspec.yaml
dependencies:
  luamris_ui:
    git:
      url: https://github.com/LumarisTeam/luamris_ui
      ref: v0.7.1
  cupertino_ui: ^1.1.3
  material_ui: ^1.7.0
```

```dart
import 'package:luamris_ui/luamris_ui.dart';
```

> 零额外状态管理依赖。开箱即用。
>
> 组件基于 `cupertino_ui` 和 `material_ui`，应用必须依赖它们，不要混用 `package:flutter/material.dart` 或 `package:flutter/cupertino.dart`：两边的同名类型互不相通。

---

## 快速上手

### Cupertino 应用（推荐 iOS 风格）

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

void main() {
  runApp(const MyCupertinoApp());
}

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
```

### Material 应用

```dart
import 'package:material_ui/material_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

void main() {
  runApp(const MyMaterialApp());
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
```

> `McThemeData.materialTheme()` 自动配置 `ColorScheme`、`AppBarTheme`、`CardTheme`、`InputDecorationTheme` 等全部组件主题，无需额外设置。

### 页面示例

```dart
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return McPageScaffold(
      title: '我的课表',
      child: Column(
        children: [
          McButton.primary(
            onPressed: () {},
            child: const Text('添加课程'),
          ),
          const SizedBox(height: 12),
          McCard.glass(
            child: McListTile(
              title: const Text('高等数学'),
              subtitle: const Text('周一 8:00–9:40 · 教三楼 101'),
            ),
          ),
          const SizedBox(height: 8),
          McEmpty.placeholder(
            icon: CupertinoIcons.calendar_badge_plus,
            title: '暂无课程',
            description: '点击上方按钮开始创建课表',
          ),
        ],
      ),
    );
  }
}
```

---

## 设计理念

**只记一个入口：`context.mc`。** 所有颜色、字体、圆角、阴影、装饰全部通过 `context.mc.xxx` 获取，暗色模式自动跟随。

```dart
final bg      = context.mc.background;   // Color，自动跟随亮/暗
final card    = context.mc.cardDecoration(); // BoxDecoration
final title   = context.mc.textTitle;    // TextStyle
final r       = context.mc.radiusLg;     // 16
final primary = context.mc.primary;      // Color，主色调
```

完整的令牌表请查看 [设计令牌](design-tokens.md)。

---

## 主题切换

`CupertinoApp` 通过 `CupertinoThemeData(brightness:)` 切换，`MaterialApp` 通过 `themeMode` 切换，`context.mc` 自动跟随。

### Cupertino 方式

```dart
class MyApp extends StatefulWidget { ... }

class _MyAppState extends State<MyApp> {
  Brightness? _brightness; // null 表示跟随系统

  @override
  Widget build(BuildContext context) {
    final dark =
        (_brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    return CupertinoApp(
      theme: CupertinoThemeData(brightness: _brightness),
      builder: (context, child) => McThemeData.wrap(child: child!),
      home: CupertinoButton(
        onPressed: () {
          setState(() {
            _brightness = dark ? Brightness.light : Brightness.dark;
          });
        },
        child: Icon(dark
            ? CupertinoIcons.moon_fill
            : CupertinoIcons.sun_max_fill),
      ),
    );
  }
}
```

### Material 方式

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.system, // 或 ThemeMode.dark / ThemeMode.light
      theme: McThemeData.materialTheme(McColors.light),
      darkTheme: McThemeData.materialTheme(McColors.dark),
      home: const MyHomePage(),
    );
  }
}
```

---

## 示例应用

```bash
cd example && flutter run
```

底部导航分三部分：**组件**逐个演示，**样式**切换液态玻璃、深浅色、主题色和文字大小并列出全部令牌，**综合**用这些组件拼成一个课表页面。在「样式」里的改动对整个示例即时生效。

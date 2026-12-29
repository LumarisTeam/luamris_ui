# APP_DESIGN.md — luamris_ui 接入与 AI 开发最佳实践

> 适用版本：`luamris_ui 0.7.0`（Flutter `>= 3.47.7`，Dart `^3.13.0`）
>
> 面向两类读者：
> - **AI 编程助手**：把本文件作为生成 / 修改 App 界面时的强制规范。
> - **接入开发者**：用最短路径了解如何正确使用组件库，以及如何让 AI 按最佳方式接入。
>
> 完整文档见 [`docs/`](docs/components.md)（[快速上手](docs/getting-started.md)、[组件文档](docs/components.md)、[设计令牌](docs/design-tokens.md)），项目总览见 [README.md](README.md)，可运行示例见 [`example/`](example/lib/main.dart)。

---

## 目录

1. [给 AI 的使用方式](#1-给-ai-的使用方式)
2. [硬性规则速查](#2-硬性规则速查必须遵守)
3. [安装与导入边界](#3-安装与导入边界)
4. [应用入口与主题](#4-应用入口与主题)
5. [设计令牌：只用 `context.mc`](#5-设计令牌只用-contextmc)
6. [页面骨架：`McPageScaffold`](#6-页面骨架mcpagescaffold)
7. [组件选型速查](#7-组件选型速查)
8. [反馈、弹层与菜单](#8-反馈弹层与菜单)
9. [表单最佳实践](#9-表单最佳实践)
10. [列表与长列表](#10-列表与长列表)
11. [响应式与桌面导航](#11-响应式与桌面导航)
12. [动效、触觉与无障碍](#12-动效触觉与无障碍)
13. [异步、状态与生命周期](#13-异步状态与生命周期)
14. [AI 常见错误对照表](#14-ai-常见错误对照表)
15. [交付前自检清单](#15-交付前自检清单)
16. [验证与测试](#16-验证与测试)
17. [参考资料](#17-参考资料)

---

## 1. 给 AI 的使用方式

### 1.1 接入方式

把本文件放在 App 仓库根目录，并让 AI 在写任何界面代码前先读它。可以任选一种方式关联：

- `AGENTS.md` / `CLAUDE.md` / `.cursor/rules` / `.github/copilot-instructions.md` 中写一行：
  `开发任何 UI 前必须先阅读根目录的 APP_DESIGN.md，并逐条遵守。`
- 直接把本文档加入对话上下文或知识库。

### 1.2 可直接粘贴的提示词

```text
你在为一个 Flutter App 开发界面，项目已经接入 luamris_ui（Apple 风格组件库）。
开始前先阅读仓库根目录的 APP_DESIGN.md，并把它当作强制规范：

1. 只从 package:cupertino_ui/cupertino_ui.dart、package:material_ui/material_ui.dart、
   package:luamris_ui/luamris_ui.dart 导入；禁止 package:flutter/material.dart 和
   package:flutter/cupertino.dart。
2. 颜色、字体、圆角、间距只用 context.mc、McTextStyles、McRadii、McSpacing，不硬编码。
3. 页面用 McPageScaffold；分组列表和设置用 McSection + McListTile；
   表单一律用 McFormSection + McField；反馈和弹层用 McFeedback / showMc* 系列。
4. 不要自己用 Cupertino/Material 原生控件重造库里已有的组件。
5. 完成后按 APP_DESIGN.md 第 15 节自检，并运行 flutter analyze。
```

### 1.3 AI 必须遵守的工作方式

1. **先查再写**：不确定某个组件是否存在或参数名时，以 `lib/luamris_ui.dart` 的导出、对应源码和 [`docs/`](docs/components.md) 文档为准；**不要猜测或发明 API**。库里没有的组件，用 `cupertino_ui` / `material_ui` 的基础组件 + `context.mc` 令牌自行组合。
2. **优先复用**：已有 `Mc*` 组件能满足需求时，不再用原生组件重新拼一个。
3. **保持项目风格**：遵循所在 App 已有的目录结构、命名和状态管理方式，不为了用组件库而引入新的状态管理 / 路由 / 网络依赖。
4. **范围克制**：只改与需求相关的文件；不要顺手重写无关页面、主题或依赖版本。
5. **可验证交付**：改动后至少运行 `flutter analyze`；涉及组件行为时补/跑测试，或说明未验证的部分。

---

## 2. 硬性规则速查（必须遵守）

| # | 规则 | 说明 |
|---|------|------|
| 1 | **导入边界** | 用 `package:cupertino_ui/cupertino_ui.dart`、`package:material_ui/material_ui.dart`、`package:luamris_ui/luamris_ui.dart`；禁止 `package:flutter/material.dart`、`package:flutter/cupertino.dart`（同名类型互不相通） |
| 2 | **主题入口** | `CupertinoApp` 在 `builder` 中放 `McThemeData.wrap`；`MaterialApp` 用 `McThemeData.materialTheme`；`McGlassTheme` 放在 App 的 `builder`（Navigator 之上） |
| 3 | **令牌唯一来源** | 颜色 / 文字 / 圆角 / 阴影 / 装饰来自 `context.mc`、`McTextStyles`、`McRadii`；间距用 `McSpacing`。禁止硬编码颜色、`.withOpacity()`、随意字号和圆角 |
| 4 | **页面骨架** | 应用页面一律 `McPageScaffold`；不直接用裸 `Scaffold` / `CupertinoPageScaffold` 搭页面内容，也不自己叠 `SafeArea` 顶部留白 |
| 5 | **分组与表单** | 设置 / 列表分组用 `McSection` + `McListTile`；表单用 `McFormSection` + `McField`（自动切换无边框分组样式）；不手写圆角卡片分组和分隔线 |
| 6 | **交互控件** | 用 `McButton`、`McSwitch`、`McCheckbox`、`McSlider`、`McSegmentedControl`、`McPopoverMenu`、`McMenuTile` 等 `Mc*` 封装，不用原生控件重造 |
| 7 | **反馈与弹层入口** | Toast：`McFeedback.showInfo/showSuccess/showError`；确认：`showMcConfirmDialog`；输入：`showMcInputDialog`；操作表：`showMcActionSheet`；底部弹层：`showMcBottomSheet`；完整流程：`showMcSheet`。不用 `showDialog`、`showCupertinoModalPopup`、`SnackBar` |
| 8 | **玻璃克制** | `McGlass` / `McCard.glass` 只用于悬浮控件或短表面；普通内容与长列表用 `McCard.flat` / `McCard.grouped`；不要玻璃套玻璃；含 WebView / 原生视图的页面用 `McPlatformViewScope.wrap` |
| 9 | **动效与触觉** | 组件自带动效和触觉；自定义动画用 `McMotion` 时长/曲线/弹簧，并按 `McMotion.reduceMotionOf(context)` 降级；不要重复触发触觉 |
| 10 | **异步安全** | 每个 `await` 之后使用 `context` / `setState` 前检查 `mounted`（`State`）或 `context.mounted`（回调内）；控制器 / FocusNode 在 `dispose` 中释放；列表项用稳定 `ValueKey` |
| 11 | **响应式与无障碍** | 触控目标不小于 44pt；图标按钮、徽章、图片选择补语义标签；不要给含文字的行写死高度；同时检查手机 / 平板 / 桌面、亮 / 暗、大字号、减弱动效 |
| 12 | **本地化与验证** | 库内默认文案为英文（`Cancel` / `OK` / `Reload` / `Close` / `Back` / `Search` 等），中文 App 必须显式传入中文；交付前运行 `flutter analyze` 与相关测试 |

---

## 3. 安装与导入边界

### 3.1 依赖

```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  luamris_ui:
    git:
      url: https://github.com/LumarisTeam/luamris_ui
      ref: v0.7.0
  cupertino_ui: ^1.1.3
  material_ui: ^1.7.0
  # 使用了 CupertinoIcons 时还需要（说明详见其 icons.dart）
  cupertino_icons: ^1.0.8
```

```bash
flutter pub get
```

- `cupertino_ui` 和 `material_ui` 是 Flutter 官方拆分出的独立包；`luamris_ui` 的组件基于它们构建，App **必须**同时依赖。
- **不要**再导入 `package:flutter/material.dart` 或 `package:flutter/cupertino.dart`：它们与上面两个包提供的是不同的同名类型（例如两个 `Theme`、两个 `Scaffold`、两个 `ColorScheme`），混用会导致 `context.mc` 读不到主题、组件类型不匹配或运行时异常。

### 3.2 导入约定

| 场景 | 推荐导入 |
|------|----------|
| Cupertino 风格 App（推荐） | `package:cupertino_ui/cupertino_ui.dart` + `package:luamris_ui/luamris_ui.dart` |
| 需要 `Scaffold` / `TabController` / `TabBarView` / `IconButton` 等 Material 侧基础件 | 再加 `package:material_ui/material_ui.dart` |
| Material 风格 App | `package:material_ui/material_ui.dart` + `package:luamris_ui/luamris_ui.dart` |

```dart
// Cupertino 应用里单独用到 Scaffold 时：
import 'package:material_ui/material_ui.dart' show Scaffold;
```

---

## 4. 应用入口与主题

### 4.1 CupertinoApp 模板（推荐）

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Brightness? _brightness; // null 表示跟随系统

  void _toggleTheme() {
    final systemDark = WidgetsBinding
            .instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    final dark = _brightness == null
        ? systemDark
        : _brightness == Brightness.dark;
    setState(() => _brightness = dark ? Brightness.light : Brightness.dark);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      theme: CupertinoThemeData(brightness: _brightness),
      // 关键：必须放在 builder 里（Navigator 之上），弹窗、菜单、Toast 才能读到主题和玻璃样式
      builder: (context, child) => McGlassTheme(
        style: McGlassStyle.liquid, // 设备不支持时自动回退 frosted
        child: McThemeData.wrap(child: child!),
      ),
      home: _HomePage(onToggleTheme: _toggleTheme),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return McPageScaffold(
      title: '我的课表',
      child: Center(
        child: McButton.primary(
          onPressed: onToggleTheme,
          child: const Text('切换深浅色'),
        ),
      ),
    );
  }
}
```

> `McThemeData.wrap` 不传 `colors` 时会从环境 `CupertinoTheme.brightness` 自动选择 `McColors.light / dark`，所以切换 `CupertinoThemeData(brightness:)` 即可驱动整个界面。

### 4.2 MaterialApp 模板

```dart
import 'package:material_ui/material_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

MaterialApp(
  theme: McThemeData.materialTheme(McColors.light),
  darkTheme: McThemeData.materialTheme(McColors.dark),
  themeMode: ThemeMode.system,
  builder: (context, child) => McGlassTheme(
    style: McGlassStyle.liquid,
    child: child!,
  ),
  home: const HomePage(),
);
```

`McThemeData.materialTheme()` 会自动配置 `ColorScheme`、`AppBarTheme`、`CardTheme`、`InputDecorationTheme`、`DialogTheme`、`SnackBarTheme` 和 `cupertinoOverrideTheme`，并通过 `ThemeExtension` 注入 `McColors`，**不需要**再手写 `ThemeData(...)`。

### 4.3 主题定制

```dart
// 自定义品牌色：primary 与 primarySoft 要成对替换
final light = McColors.light.copyWith(
  primary: const Color(0xFF248A3D),
  primarySoft: const Color(0xFF248A3D).withValues(alpha: 0.12),
);
final dark = McColors.dark.copyWith(
  primary: const Color(0xFF30D158),
  primarySoft: const Color(0xFF30D158).withValues(alpha: 0.15),
);
```

- 其余语义色（`success` / `warning` / `destructive` / 多色板 `indigo` 等）也会自动跟随亮暗；自定义色板全部通过 `McColors` 提供，**不要**在页面里直接引用具体色值。
- `McThemeData.materialTheme(colors, fontFamily: ..., locale: ...)` 支持自定义字体与长文案语言；无特殊要求时保持系统字体，不额外指定 `fontFamily`。
- 所有页面只通过 `context.mc` 取色，不要缓存 `McColors.light` 到全局静态变量。

### 4.4 液态玻璃（Liquid Glass）

- 默认样式为 `McGlassStyle.liquid`：仅在 **iOS 26+、支持着色器滤镜、未开启高对比度** 时生效；否则自动回退到 `McGlassStyle.frosted`（毛玻璃）。无需自己写平台判断。
- 需要全局强制毛玻璃时：

```dart
McGlassTheme(style: McGlassStyle.frosted, child: child)
```

- 在 `builder` 中放 `McGlassTheme` 的原因：菜单、对话框、操作表、Toast 都插到根 `Overlay`，`builder` 位于 Navigator 之上，才能覆盖它们。
- 在 `builder` 之外创建的弹层 / 路由，需要 `McGlassTheme.capture(context)` 捕获并带入；库内的 `showMc*`、`McFeedback` 已自动处理。
- 手绘卡片需要与 `McCard` 相同圆角时，用 `McGlassTheme.cardRadiusOf(context)`（液态玻璃下为 26，否则 18）。
- 条件分支判断当前是否液态玻璃：`McGlassTheme.isLiquid(context)`；需要控制中性填充时用 `McGlass.controlFillOf(context)` / `McGlass.contentFillOf(context)` / `McGlass.trackFillOf(context)`。
- 玻璃区域做淡入淡出时用 `McGlassFadeTransition`，不要直接给玻璃套 `Opacity` / `FadeTransition`（液态玻璃会失效）。
- 仅测试中可用 `McGlassTheme.debugLiquidSupportedOverride`，用完记得恢复 `null`。

### 4.5 含 WebView / 原生地图的页面

```dart
McPlatformViewScope.wrap(
  McPageScaffold(
    title: '校园地图',
    child: WebViewWidget(controller: _controller),
  ),
)
```

原生视图无法被着色器采样，不加 `McPlatformViewScope` 时浮层里的页面文字会直接透出来。加上后该页打开的弹窗、菜单、Toast 会自动使用毛玻璃样式。

---

## 5. 设计令牌：只用 `context.mc`

所有令牌集中在 `context.mc`（`McTheme`），亮暗自动切换。**任何页面代码里出现 `Color(0xFF...)`、`fontSize: 15`、`BorderRadius.circular(12)` 这类字面量，都应先考虑是否有对应令牌。**

### 5.1 颜色

| 分类 | 常用令牌（`context.mc.xxx`） | 用途 |
|------|------------------------------|------|
| 强调 | `.primary` `.primarySoft` `.primaryForeground` | 主按钮、链接、选中态、图标底色 |
| 背景 | `.background` `.groupedBackground` `.card` `.cardOverlay` `.cardForeground` | 页面 / 卡片 / 浮层表面 |
| 容器 | `.secondary` `.muted` `.surfaceRaised` `.surfaceMuted` `.surfaceSunken` | 分组次级背景、输入填充、凹陷轨道 |
| 文字 | `.foreground` `.secondaryLabel` `.tertiaryLabel` `.quaternaryLabel` `.inverseLabel` | 正文 / 说明 / 占位 / 反色 |
| 分隔 | `.separator` `.border` `.borderStrong` `.input` | 分隔线、边框、输入框底色 |
| 语义 | `.success` `.successSoft` `.warning` `.warningSoft` `.destructive` `.dangerSoft` `.hot` | 成功 / 警告 / 危险 / 热门 |
| 多色板 | `.indigo` `.purple` `.pink` `.cyan` `.yellow`（各有 `...Soft`） | 标签、头像、分类色 |
| 效果 | `.onAccent` `.selectionFill` `.shadowColor` `.skeletonBase` `.skeletonHighlight` | 选中填充、阴影、骨架屏 |

- iOS 风格别名可用：`.appBackground`、`.cardBackground`、`.label`、`.danger`、`.mutedForeground`；新代码优先用主名称。
- 半透明色统一用 `.withValues(alpha: ...)`（不要用已弃用的 `.withOpacity()`）。
- 需要状态色背景时使用对应的 `...Soft` 令牌（如 `context.mc.successSoft`），不要自己把主色调淡。

### 5.2 文字

`context.mc.textXxx`（与 `McTextStyles.xxx(context)` 等价）：

| 令牌 | 字号 / 字重 | 用途 |
|------|-------------|------|
| `.textHero` | 32 / w800 | 大标题 |
| `.textTitle` | 24 / w700 | 页面标题 |
| `.textSection` | 18 / w700 | 区块标题 |
| `.textBody` | 16 / normal | 正文 |
| `.textMuted` | 14 / normal | 说明文字 |
| `.textLabel` | 12 / w600 | 标签 / 徽章 |

Apple HIG 光学字号 `McTextStyles`：`largeTitle`（34）、`navTitle`（17 semibold）、`callout`（16）、`subhead`（15）、`footnote`（13）、`tabLabel`（10）。页面标题交给 `McPageScaffold`，普通内容优先用 `textBody` / `textMuted`，列表行文字由 `McListTile` / `McSection` 自动设置样式，**不要**给列表行再包一层 `TextStyle(fontSize: ...)`。

### 5.3 间距与圆角

```dart
McSpacing.xxs // 4
McSpacing.xs  // 8
McSpacing.sm  // 12
McSpacing.md  // 16  手机页面边距 / 标准间隔
McSpacing.lg  // 20
McSpacing.xl  // 24  区块间隔
McSpacing.xxl // 32
McSpacing.minTouchTarget // 44
```

`context.mc.radiusXs … radiusXxl` 以及语义圆角：
`radiusControl`(8)、`radiusNavigation`(12，按钮 / 输入框)、`radiusPanel`(16)、`radiusCard`(18)、`radiusTile`(22)、`radiusSheetTop`(18)、`radiusPill`(999)。也可用 `McRadii.*` 静态常量与 `McRadii.cardBorder` 等现成 `BorderRadius`。

- 页面外层间距由 `McPageScaffold` 统一处理（手机 16 / 平板桌面 24），**不要**再给 `child` 外套 `Padding(EdgeInsets.all(16))`。
- 区块之间用 `SizedBox(height: McSpacing.xl)`；同一行控件之间用 `McSpacing.sm` / `xs`。不要自造 13 / 15 / 18 等间距。
- 卡片圆角交给 `McCard` / `McSection` / `McGlass`，自己绘制时用 `context.mc.cardShape()`、`McSmoothCorners.shape(...)` 或 `McRadii.cardBorder`。

### 5.4 装饰、形状与阴影

| API | 说明 |
|-----|------|
| `context.mc.cardDecoration()` | 标准卡片背景 + 细边框 |
| `context.mc.glassDecoration()` | 玻璃风格装饰（静态场景；动态模糊用 `McCard.glass`） |
| `context.mc.mutedDecoration()` | 次要背景、无边框 |
| `context.mc.pillDecoration()` | 药丸容器（徽章、chip） |
| `context.mc.cardShape()` | 平滑圆角卡片形状（可带边框） |
| `context.mc.shadowCard` / `cardShadow` | 阴影；暗色下 `cardShadow` 为空 |
| `McSmoothCorners.shape(...)` / `McSmoothCorners.clip(...)` | Apple 平滑圆角 |

---

## 6. 页面骨架：`McPageScaffold`

`McPageScaffold` 同时支持 `CupertinoApp` 和 `MaterialApp`，负责：滚动内容延伸到顶栏下方与屏幕底边、大标题 / 紧凑标题、下拉刷新、内嵌搜索、底部固定栏、底部导航栏避让、宽屏居中、响应式内边距和 `RepaintBoundary`。

### 6.1 参数速查

| 参数 | 说明 |
|------|------|
| `title` / `titleWidget` | 标题字符串，或替换成自定义 Widget（如搜索框） |
| `navigationBarStyle` | 默认 `large`（大标题滚动后收进顶栏）；`McNavigationBarStyle.compact` 始终显示紧凑标题 |
| `leading` / `onBackPressed` | 替换返回键 / 接管返回行为；根页面也能通过 `onBackPressed` 显示返回键 |
| `trailing` / `actions` | 单个操作 / 多个操作（两者互斥） |
| `bottom` | 顶栏下方的 `PreferredSizeWidget`，通常放 `McTabBar` |
| `onRefresh` | 下拉刷新 `Future<void> Function()?` |
| `searchConfig` | `McPageSearchConfig(placeholder:, cancelText:, onChanged:, onSubmitted:, onCancel:)` 内嵌随内容滚动的搜索框 |
| `bottomBar` | 悬浮在内容末尾的固定栏（如主按钮） |
| `bottomNavigationBar` | 底部标签栏，通常传 `McBottomBar`；页面主体会自动为它留出底部空间 |
| `maxContentWidth` / `padding` | 覆盖默认的宽屏最大宽度 / 页面内边距 |
| `keyboardDismissBehavior` / `resizeToAvoidBottomInset` | 键盘处理 |
| `child` **或** `slivers` | 二选一，不能同时传 |
| `.builder` 构造 | 页面自带滚动容器（如 `TabBarView`、`ListView`）时使用：`bodyBuilder(context, safePadding)`，`safePadding` 已包含顶栏和安全区，自行加到滚动容器 `padding` 上 |

**使用要点**

- `child` 模式会自动加上响应式左右留白、宽屏居中和 `maxContentWidth`。
- **`slivers` 模式不会自动加左右留白或居中**，需要自己用 `SliverPadding(padding: McResponsive.sliverPagePadding(context), ...)` 包裹；`McSliverCenter` 必须放在最后，用来居中加载 / 空态。
- `McPageScaffold` 已经处理安全区，**不要**在内部再套 `SafeArea(top: true)`。
- 根页面 / 主标签页不需要手动隐藏返回键；有上级路由时自动显示。
- 需要完全自定义滚动视图（`TabBarView`、`NestedScrollView` 等）时用 `McPageScaffold.builder`，不要用 `child` 里再包 `ListView`。

### 6.2 配方 A：标准设置 / 列表页

```dart
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _reminder = true;
  int _leadTime = 15;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    return McPageScaffold(
      title: '设置',
      maxContentWidth: 640,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          McSection(
            header: const Text('提醒'),
            footer: const Text('每天只提醒一次。'),
            trailing: McSectionAction(
              icon: CupertinoIcons.arrow_clockwise,
              label: '同步',
              onPressed: () => McFeedback.showInfo(context, message: '已同步'),
            ),
            children: [
              McListTile(
                leading: Icon(CupertinoIcons.bell, color: m.primary),
                title: const Text('课前提醒'),
                trailing: McSwitch(
                  value: _reminder,
                  onChanged: (value) => setState(() => _reminder = value),
                ),
              ),
              McMenuTile<int>(
                leading: Icon(CupertinoIcons.timer, color: m.primary),
                title: const Text('提前时间'),
                placeholder: '请选择',
                selectedValue: _leadTime,
                enabled: _reminder,
                items: const [
                  McPopoverMenuItem(value: 5, label: '5 分钟'),
                  McPopoverMenuItem(value: 15, label: '15 分钟'),
                  McPopoverMenuItem(value: 30, label: '30 分钟'),
                ],
                onSelected: (value) => setState(() => _leadTime = value),
              ),
            ],
          ),
          const SizedBox(height: McSpacing.xl),
          McSection(
            header: const Text('账号'),
            children: [
              McListTile(
                leading: Icon(CupertinoIcons.person, color: m.primary),
                title: const Text('个人资料'),
                showChevron: true,
                onTap: () => Navigator.of(context).push(
                  McPageRoute<void>(
                    title: '个人资料',
                    builder: (_) => const ProfilePage(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

### 6.3 配方 B：长列表（Sliver 懒加载）

```dart
McPageScaffold(
  title: '全部课程',
  slivers: [
    if (_items.isEmpty && _loading)
      const McSliverCenter(child: McLoading(title: '正在加载'))
    else if (_items.isEmpty)
      const McSliverCenter(
        child: McEmpty.placeholder(
          icon: CupertinoIcons.calendar_badge_plus,
          title: '暂无课程',
          description: '点击右上角添加一门课',
          card: false,
        ),
      )
    else
      SliverPadding(
        padding: McResponsive.sliverPagePadding(context),
        sliver: McSliverSection(
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final item = _items[index];
            return McListTile(
              title: Text(item.name),
              subtitle: Text(item.time),
              showChevron: true,
              onTap: () => _open(item),
            );
          },
        ),
      ),
  ],
)
```

- 列表很长（几十项以上）用 `McSliverSection` 懒构建；短列表直接 `McSection(children: [...])` 即可。
- `McSliverSection` 只有卡片本体，没有标题；标题用 `McSectionHeader`，通常放在上面的 `SliverToBoxAdapter` 里并自己加水平留白。
- 空态 / 错误态放在整页居中位置时传 `card: false`，否则会多出一层玻璃卡片。

### 6.4 配方 C：标签页

```dart
DefaultTabController(
  length: _tabs.length,
  child: Builder(
    builder: (context) => McPageScaffold.builder(
      title: '培养方案',
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(kTextTabBarHeight),
        child: McTabBar(
          controller: DefaultTabController.of(context),
          labels: _tabs,
        ),
      ),
      bodyBuilder: (context, safePadding) => TabBarView(
        children: [
          for (final tab in _tabs)
            ListView(
              padding: safePadding + const EdgeInsets.all(McSpacing.md),
              children: [
                McSection(
                  children: [
                    for (var i = 1; i <= 10; i++)
                      McListTile(title: Text('$tab 课程 $i')),
                  ],
                ),
              ],
            ),
        ],
      ),
    ),
  ),
)
```

- 标签数量或标题动态变化（来自接口）时用 `McTabBar.controlled(labels:, selectedIndex:, onSelected:, trailing:)`，不需要 `TabController`。
- 顶栏上的标签栏高度用 `kTextTabBarHeight`（来自 `material_ui`）。
- `McToolBar` 是 macOS 风格工具栏，与 `McTabBar` 不是一类，不要混用。

---

## 7. 组件选型速查

**原则：先查下表，表里有的一律用库组件；表里没有的才用 `cupertino_ui` / `material_ui` 的基础组件搭配 `context.mc` 组合。**

| 需求 | 首选组件 / 函数 | 不要用 / 注意 |
|------|-----------------|---------------|
| 页面骨架 | `McPageScaffold`（`.builder`） | 裸 `Scaffold` / `CupertinoPageScaffold`（App 级外壳除外） |
| 顶栏 | `McPageScaffold` 自动生成 `McAppBar`；需要单独用时 `McAppBar` | 自己拼 `AppBar` / `CupertinoNavigationBar` |
| 主标签页页头 | `McPageHeader` | 手写标题行 |
| 顶栏下的标签栏 | `McTabBar` / `McTabBar.controlled` | `TabBar` |
| 底部导航（手机） | `McBottomBar`（+ `Scaffold(extendBody: true)` 或 `McPageScaffold.bottomNavigationBar`） | `BottomNavigationBar` / 手写 |
| 平板窄侧栏 | `McNavigationRail`（与 `McBottomBar` 共用 `McBottomBarItem`） | 手写侧栏 |
| 桌面 / 平板侧边栏 | `McSidebarShell` + `McSidebar` + `McSidebarDestination`；`McSidebarUserTile` | 手写侧栏 |
| 自适应导航外壳 | `McAdaptiveNavigationShell`（手机底部栏 / 宽屏侧边栏） | 只支持 `McSidebarDestination`，手机端是 `CupertinoTabBar` |
| 桌面工具栏 | `McToolBar` + `McToolBarIconButton` / `McToolBarPullDownButton` / `McToolBarSpacer` / `McToolBarCustomItem` | 手写按钮行 |
| 分组列表 / 设置 | `McSection` + `McListTile` | `ListView` 里堆 `Card` |
| 懒加载长列表 | `McSliverSection` + `McSectionHeader` | 一次构建全部 `McSection` 行 |
| 列表行 | `McListTile` | `ListTile` / `CupertinoListTile` 重造 |
| 事件 / 课程行 | `McEventTile` + `McEventMeta` | 用 `McListTile` 拼色条元数据 |
| 数字统计 chip | `McStatChip` | 手写图标 + 文字 |
| 普通卡片 | `McCard.flat`（平面）/ `McCard.elevated`（带阴影）/ `McCard.grouped` / `McCard.groupedList` | `Card`；长内容不要用 `McCard.glass` |
| 浮动玻璃卡片 | `McCard.glass` | 列表中大量使用（性能差） |
| 按钮 | `McButton.primary / secondary / ghost / danger`（`icon` / `loading` / `expand` / `size`） | `CupertinoButton` / `ElevatedButton` / `TextButton` 手写样式 |
| 开关 | `McSwitch` | `CupertinoSwitch` / `Switch` |
| 圆形勾选 | `McCheckbox(semanticLabel:)` | 手写勾选 |
| 滑块 | `McSlider`（参数同 Material `Slider`） | `Slider` 直接暴露样式 |
| 分段控件 | `McSegmentedControl<T>` | `CupertinoSlidingSegmentedControl` / `SegmentedButton` |
| 下拉菜单 | `McPopoverMenu<T>` 或 `McMenuTile<T>`（设置行内嵌选择） | `PopupMenuButton` / `DropdownButton` |
| 长按菜单 | `McContextMenu` + `McContextMenuAction` | 自己监听长按弹菜单 |
| 滑动操作 | `McSwipeAction` + `McSwipeActionItem` | 自己写 `Dismissible` / 手势 |
| 文本 / 密码输入 | `McField.text` / `McField.password` | `TextField` / `CupertinoTextField` |
| 分组表单 | `McFormSection`（内嵌 `McField` 自动变无边框行）+ `McFormRow` | 手写 `Form` 行和分隔线 |
| 搜索框 | `McSearchField`；页面内搜索优先 `McPageScaffold.searchConfig` | 自己拼输入框 |
| 验证码 | `McCodeField`（六位，3+3，自动填充，长按粘贴） | 六个独立输入框 |
| 选图网格 | `McImagePickerGrid`（选图、权限、上传由 App 负责） | 手写九宫格删除遮罩 |
| 头像 | `McAvatar`（任意 `ImageProvider`，无图时首字母） | `CircleAvatar` |
| 网络图片 | `McNetworkImage`（大图外面包 `ResizeImage`）；`McImagePickerGrid` 已按格子解码 | 直接 `Image.network` 无占位无错误态 |
| 徽章 / 标签 | `McBadge` / `.neutral` / `.success` / `.warning` / `.error` | 自绘圆角标签 |
| 空态 / 错误重试 | `McEmpty.placeholder` / `McEmpty.retry`（页内居中或卡片内传 `card: false`） | 裸 `Center(Text(...))` |
| 加载中 | `McLoading`（`compact: true` 放行内）；整页居中配 `McSliverCenter` | 裸 `CupertinoActivityIndicator` |
| 骨架屏 | `McShimmerLoading` + `McListItemSkeleton` / `McCardSkeleton` / `McSkeletonBox` 等 | 自己实现闪动 |
| Toast | `McFeedback.showInfo / showSuccess / showError` | `SnackBar` / `Fluttertoast` |
| 确认对话框 | `showMcConfirmDialog`（危险操作传 `destructive: true`） | `showDialog(AlertDialog)` |
| 输入对话框 | `showMcInputDialog`（返回 `String?`） | 手写 `AlertDialog` + `TextField` |
| 多操作 / 自定义对话框 | `showMcDialog<T>` + `McDialogAction<T>` | `showCupertinoDialog` |
| 操作表 | `showMcActionSheet<T>` / `McActionSheetOption<T>` | `CupertinoActionSheet` |
| 底部弹层 / 短表单 | `showMcBottomSheet<T>`（可传 `detents`、`scrollable`、`showCloseButton`） | `showModalBottomSheet` / `showCupertinoModalPopup` |
| 完整子流程 / 大表单 | `showMcSheet<T>`（手机原生卡片式模态页，桌面居中玻璃窗） | 用页面硬跳转或自造全屏弹层 |
| 页面转场 | `McPageRoute`（HIG 视差 + 边缘返回 + 减弱动效降级） | `MaterialPageRoute` / `CupertinoPageRoute` |
| 双栏布局 | `McTwoPane` | 手写 `LayoutBuilder` |
| 响应式居中 / 最大宽度 | `McResponsiveCenter`、`McResponsiveSliverPadding`、`McResponsive.*` | 魔法数字 |
| 按压 / 悬停 / 入场 / 列表错峰 | `McAnimatedCard`、`McInteractiveCard`、`McHoverCard`、`McAnimatedButton`、`McAnimatedListItem`、`McMotionEntrance` | 自写 `AnimatedContainer` / `GestureDetector` 反馈 |
| 液态玻璃果冻动效 | `McJellyPress` / `McJellyPop`（仅液态玻璃下生效） | 在所有平台自写缩放 |
| 变化的数字 / 文本滚动 | `McRollingText`（变化的字符滚动，数字按增减方向） | 自写数字翻牌动画 |
| 触觉反馈 | `McHaptics.selection / light / medium / heavy` | 直接 `HapticFeedback.*` |

> 不确定是否存在某个组件时，先读 [`lib/luamris_ui.dart`](lib/luamris_ui.dart) 的导出列表；**不要臆造 `McXxx` 名称**。

---

## 8. 反馈、弹层与菜单

### 8.1 决策表

| 用户场景 | 使用 | 关键点 |
|----------|------|--------|
| 操作完成的轻提示（成功 / 失败 / 信息） | `McFeedback.showSuccess / showError / showInfo` | 非阻塞，3 秒自动消失；同一时间只显示一条，新的替换旧的；函数在 Toast 出现后立即返回 |
| 不可逆 / 危险操作前确认 | `showMcConfirmDialog` | 返回 `true` / `false` / `null`（点遮罩或返回键关闭）；危险操作传 `destructive: true` |
| 单行文本输入 | `showMcInputDialog` | 返回 `String?`，取消 / 关闭为 `null`；可传 `obscureText`、`keyboardType`、`initialValue` |
| 多个选项的操作表 | `showMcActionSheet<T>` | 返回选项值或 `null`（关闭）；`T` 非空，需要“不选”时用记录类型 `({T? value})` 包一层 |
| 轻量底部弹层 / 选择器 / 短表单 | `showMcBottomSheet<T>` | 默认悬浮卡片 + 手柄，自动避让键盘；`detents` 多档高度；手机 / 平板自动适配 |
| 完整子流程、大表单、详情流 | `showMcSheet<T>` | 手机端卡片堆叠式模态页，平板 / 桌面居中玻璃窗；适合需要返回值的流程 |
| 触发控件旁的下拉选择 | `McPopoverMenu<T>` / `McMenuTile<T>` | `child` 不要再挂 `onTap`；`matchTriggerWidth: true` 与触发器等宽 |
| 长按对象弹出操作 | `McContextMenu` | 危险项自动排后；液态玻璃下变为玻璃菜单 |
| 列表行左右滑动操作 | `McSwipeAction` | 默认只露出按钮，点击才执行；全滑执行需显式开启 `allowLeftFullSwipe` / `allowRightFullSwipe` |

### 8.2 Toast

```dart
McFeedback.showSuccess(context, message: '已保存');
McFeedback.showError(context, message: '保存失败，请重试');
McFeedback.showInfo(context, message: '已复制', title: '提示');
```

- **不要 `await McFeedback.show*` 后做后续逻辑**：它只等 Toast 插入，不等消失。
- 连续触发的 Toast 会互相替换，不要把关键信息只放在 Toast 里（重要结果应体现在界面状态中）。
- 需要用户决定或输入时不要用 Toast，改用对话框 / 操作表。

### 8.3 确认与输入对话框

```dart
Future<void> _delete(Post post) async {
  final confirmed = await showMcConfirmDialog(
    context: context,
    title: '删除帖子',
    message: '删除后无法恢复，确定删除吗？',
    cancelText: '取消',
    confirmText: '删除',
    destructive: true,
    barrierDismissible: false,
  );
  if (confirmed != true || !mounted) return; // ← 关键：await 后检查 mounted
  await _repository.delete(post.id);
  if (!mounted) return;
  setState(() => _posts.removeWhere((p) => p.id == post.id));
  McFeedback.showSuccess(context, message: '已删除');
}

Future<void> _rename() async {
  final name = await showMcInputDialog(
    context: context,
    title: '修改昵称',
    hintText: '请输入昵称',
    initialValue: _nickname,
    cancelText: '取消',
    confirmText: '保存',
  );
  if (name == null || !mounted) return; // null 表示取消 / 关闭
  setState(() => _nickname = name.trim());
}
```

- `showMcInputDialog` 返回 `null` 表示取消或关闭；返回空字符串表示用户确认了空输入，需要自己校验。
- `showMcConfirmDialog` 默认 `barrierDismissible: true`，危险操作建议传 `false` 防止误触关闭；关闭仍返回 `null`，统一用 `!= true` 判断放弃。
- 旧入口 `McFeedback.confirm(...)` 仍可用，新代码优先 `showMcConfirmDialog`。

### 8.4 操作表

```dart
enum PostAction { share, report, delete }

final action = await showMcActionSheet<PostAction>(
  context: context,
  title: '帖子操作',
  cancelText: '取消',
  options: const [
    McActionSheetOption(
      value: PostAction.share,
      label: '分享',
      icon: CupertinoIcons.share,
    ),
    McActionSheetOption(
      value: PostAction.report,
      label: '举报',
      icon: CupertinoIcons.flag,
    ),
    McActionSheetOption(
      value: PostAction.delete,
      label: '删除',
      isDestructive: true,
    ),
  ],
);
if (action == null || !mounted) return;
switch (action) {
  case PostAction.share:
    // ...
  case PostAction.report:
    // ...
  case PostAction.delete:
    await _delete(post);
}
```

- 单选场景传 `selectedValue`，当前项会显示勾选。
- 传入 `cancelText`（默认取本地化文案，中文 App 建议显式传“取消”）。
- 选项的 `value` 不能为 `null`：`T extends Object`。需要“清除选择”之类的空值选项时，用记录类型包一层，例如 `showMcActionSheet<({Tag? tag})>`。

### 8.5 底部弹层与 Sheet

```dart
// 轻量短表单 / 选择器
final course = await showMcBottomSheet<Course>(
  context: context,
  showCloseButton: true,
  scrollable: true,
  detents: const [0.4, 0.75],
  initialDetentIndex: 0,
  builder: (sheetContext) => _AddCourseSheet(
    onDone: (course) => Navigator.of(sheetContext).pop(course),
  ),
);
if (course == null || !mounted) return;
setState(() => _courses.add(course));

// 完整子流程
final result = await showMcSheet<bool>(
  context: context,
  builder: (_) => const EditProfilePage(),
);
```

关键规则：

- `showMcBottomSheet` **默认已避让键盘**：`builder` 里 `MediaQuery.viewInsetsOf(context).bottom` 为 0，**不要**再自己加键盘内边距（旧代码里的手动 padding 要删掉）；确需自行处理时传 `avoidKeyboard: false`。
- `detents` 必须严格递增，取值 `(0, 0.85]`；`initialDetentIndex` 从 0 开始；内容超过最低档时传 `scrollable: true`。
- 底部有标签栏时传 `bottomInset`（标签栏自身高度，不含安全区），弹层会浮在标签栏上方。
- 弹层通过 `Navigator.of(sheetContext).pop(value)` 返回值；取消 / 关闭返回 `null`。
- 平板 / 桌面端 `showMcBottomSheet` 自动变成居中对话框，`detents` / `bottomInset` 不适用。
- 普通页面内的对话框、菜单、Toast 已自动捕获 `McGlassTheme` 和 InheritedTheme，不需要手动包裹。

### 8.6 下拉菜单、菜单行与长按菜单

```dart
// 触发控件旁的下拉菜单：child 不要再挂 onTap
McPopoverMenu<int>(
  items: const [
    McPopoverMenuItem(value: 0, label: '第一学期'),
    McPopoverMenuItem(value: 1, label: '第二学期', icon: CupertinoIcons.calendar),
  ],
  selectedValue: _term,
  matchTriggerWidth: true,
  onSelected: (value) => setState(() => _term = value),
  child: const Text('选择学期'),
);
```

- 设置 / 表单行内选择优先用 `McMenuTile<T>`（见 6.2），它自带“标题 + 当前值 + 箭头”和禁用 / 加载态；`items` 为空时不会打开。
- `McPopoverMenu` 的 `child` 只负责外观和布局，**不要再给它挂 `onTap` / `onLongPress`**；需要长按打开传 `openOnLongPress: true`。
- 需要打开时浮起触发控件用 `liftChild: true`；禁用某行用 `enabled: false`。
- 长按卡片弹出操作：

```dart
McContextMenu(
  actions: [
    McContextMenuAction(
      label: '复制',
      icon: CupertinoIcons.doc_on_doc,
      onPressed: () => McFeedback.showInfo(context, message: '已复制'),
    ),
    McContextMenuAction(
      label: '删除',
      icon: CupertinoIcons.trash,
      isDestructive: true,
      onPressed: _delete,
    ),
  ],
  child: McCard.elevated(child: _content),
)
```

### 8.7 滑动操作

```dart
McSwipeAction(
  key: ValueKey(item.id), // 列表变化时必须用稳定 key
  borderRadius: BorderRadius.zero, // 放在 McSection / 分组卡片内时
  rightActions: [
    McSwipeActionItem(
      label: '删除',
      icon: CupertinoIcons.trash,
      isDestructive: true,
      onPressed: () => _delete(item),
    ),
  ],
  child: McListTile(title: Text(item.title)),
)
```

- 滑动默认只展开按钮，点击按钮才执行；如需“滑到底直接执行”，显式设置 `allowLeftFullSwipe` / `allowRightFullSwipe: true`，并确认操作可撤销或已有二次确认。
- 每侧建议 1–2 个按钮；数据更新、删除确认由业务方负责；父级必须有有限宽度。
- 读屏会提供语义操作，无需额外包裹；列表重排时保留 `key`。

---

## 9. 表单最佳实践

```dart
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _api.save(name: _name.text.trim());
      if (!mounted) return;
      McFeedback.showSuccess(context, message: '已保存');
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      McFeedback.showError(context, message: '保存失败，请重试');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return McPageScaffold(
      title: '编辑资料',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            McFormSection(
              header: const Text('基本信息'),
              footer: const Text('昵称会显示在个人主页。'),
              labelWidth: 64,
              children: [
                McField.text(
                  controller: _name,
                  label: '昵称',
                  placeholder: '请输入昵称',
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? '请输入昵称'
                      : null,
                ),
                McField.password(
                  label: '密码',
                  placeholder: '至少 8 位',
                  validator: (value) =>
                      (value == null || value.length < 8) ? '密码至少 8 位' : null,
                ),
              ],
            ),
            const SizedBox(height: McSpacing.xl),
            McButton.primary(
              expand: true,
              loading: _saving,
              onPressed: _submit,
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}
```

- **分组表单**：`McFormSection` + `McField`，进入 `McFormSection` 后 `McField` 自动切换为无边框 HIG 分组行样式，并统一 `labelWidth` 对齐；独立使用（如对话框内）自动是圆角填充样式。不要手动改样式。
- **验证**：用 `Form` + `FormFieldValidator`，在提交时 `validate()`；`McField.text/password` 自带错误提示和最大长度。
- **提交态**：`McButton.primary(loading: _saving)` 会自动显示转圈并忽略点击；不要另外再写“提交中…”占位按钮。
- **键盘**：`McPageScaffold` 默认 `keyboardDismissBehavior: manual`，可传 `ScrollViewKeyboardDismissBehavior.onDrag` 在滚动时收起键盘；表单页面不要手动包 `SingleChildScrollView` 抢滚动。
- **标签与占位**：`placeholder` 只放示例格式（如 `name@example.com`），必填 / 选填提示放 `footer` 或 `helper`；错误文案使用具体可执行的描述。
- **控制器**：`TextEditingController` / `FocusNode` 在 `dispose` 中释放；每次 `await` 后 `setState` 前检查 `mounted`。
- **弹层里的表单**：`showMcBottomSheet(scrollable: true)` + `McFormSection`，提交成功后 `Navigator.of(sheetContext).pop(result)`，不要重复添加键盘 padding。
- 需要自定义表单行（开关、选择器）时用 `McFormRow`，不要自己写一行 `Row` + `Divider`。

---

## 10. 列表与长列表

1. **短列表 / 设置**：`McSection(header:, trailing:, footer:, children: [...])`。`McListTile` 在 `McSection` 内自动使用 17pt 标题、合适内边距和从文字开始的分隔线；卡片圆角由外层裁剪，**不要**给行单独设置圆角或阴影。
2. **长列表**：用 `McSliverSection` 懒加载（见 6.3）；不要在 `McPageScaffold.child` 里塞一个上千项的 `Column` / `ListView`。
3. **自定义行**：在行内用 `McSeparatorAnchor` 包住文字，分隔线才会对齐；优先直接用 `McListTile`。
4. **点击与箭头**：可点击行传 `onTap`，需要 iOS 箭头时设 `showChevron: true`；禁用行设 `enabled: false` 并避免挂 `onTap`。
5. **`trailing` 注意**：`McListTile.trailing` 最多占屏宽一半，过长会换行；放 `McSwitch`、`McBadge`、短文本或箭头图标，不要把整段说明塞进 `trailing`。
6. **滑动操作**：放 `McSwipeAction` 并传稳定 `key`；在 `McSection` 中设置 `borderRadius: BorderRadius.zero` 让它贴合分组卡片。
7. **玻璃滥用**：列表和长内容不要用 `McCard.glass`，用 `McSection` / `McCard.flat` / `McCard.grouped`；`McCard.glass` 只适合单个突出卡片或空态。
8. **状态页**：首屏加载用 `McShimmerLoading` + 骨架预设（保留真实布局形状）；短时等待用 `McLoading`；错误用 `McEmpty.retry`；空态用 `McEmpty.placeholder`，页内/卡片内传 `card: false`。
9. **课程 / 日程**：`McEventTile(accentColor:, title:, metaRows: [[McEventMeta(...)], ...], trailing:, onTap:)`，颜色用主题色或多色板 `context.mc.indigoSoft` 等，不要硬编码调色板；如果必须按分类上色，把色值集中定义在页面数据层。
10. **刷新**：整页刷新用 `McPageScaffold(onRefresh: ...)`；局部重试按钮用 `McSectionAction(loading: ...)` 或 `McButton`。刷新结束回调里检查 `mounted` 再 `setState`。

---

## 11. 响应式与桌面导航

### 11.1 断点与宽度

| API | 说明 |
|-----|------|
| `McBreakpoints.tablet` = 768 | 平板 / 窄桌面起点 |
| `McBreakpoints.desktop` = 1100 | 宽桌面起点 |
| `McResponsive.isPhone / isTablet / isDesktop` | 按视口宽度判断 |
| `McResponsive.contentMaxWidth(context)` | 推荐内容最大宽：桌面 1180 / 平板 720 / 手机无限 |
| `McResponsive.formMaxWidth / readableMaxWidth / sheetMaxWidth` | 表单 980 / 可读文本 920 / 弹层 560（手机无限） |
| `McResponsive.pagePadding / sliverPagePadding / horizontalPadding` | 响应式页面留白 |
| `McResponsive.sidePaneWidth / twoPaneGap / listColumnCount` | 双栏和列表列数 |

- `McPageScaffold` 默认已经应用 `contentMaxWidth` 和 `pagePadding`；单独写表单 / 设置页时设 `maxContentWidth: 640`（参考示例 `SettingsPage`）可读性更好。
- 不要自己写 `MediaQuery.sizeOf(context).width > 800` 之类的魔法断点，统一用 `McBreakpoints` / `McResponsive`。

### 11.2 布局组件

- **宽屏居中**：`McResponsiveCenter(child: ...)`（自带响应式内边距和最大宽度）；sliver 页面用 `McResponsiveSliverPadding`。
- **双栏**：`McTwoPane(primary:, secondary:, secondaryWidth:, secondaryFirstOnWide: true)`，手机自动上下堆叠，桌面左右并排。
- **长文本**：限制最大宽度（`McResponsive.readableMaxWidth`），不要在大屏上铺满整行。

### 11.3 导航

| 场景 | 组件 | 注意 |
|------|------|------|
| 手机底部标签 | `McBottomBar(items:, selectedIndex:, onItemSelected:)` | 用 `McBottomBarItem(icon:, selectedIcon:, label:, badge:, badgeSemanticLabel:)`；配 `Scaffold(extendBody: true)` 或 `McPageScaffold.bottomNavigationBar`；再次点击已选中项也会触发回调（可用于回顶） |
| 平板窄侧栏 | `McNavigationRail(items:, selectedIndex:, onItemSelected:)` | 与 `McBottomBar` 共用 item；在 `Row` 里用 `MediaQuery.removePadding(context: context, removeLeft: true, child: page)` 去掉左侧安全区（RTL 用 `removeRight`）；当前页不在 items 时 `selectedIndex: -1` |
| 桌面侧边栏 | `McSidebarShell(sidebar:, child:, toolbar:, controller:, initialWidth:, minWidth:, maxWidth:)` + `McSidebar` + `McSidebarDestination` | 父级必须提供**有限宽高**；需要状态控制时在 `State` 里创建 `McSidebarController` 并 `dispose`；`McSidebarUserTile` 放用户入口；`selectedIndex: -1` 表示未选中；`isWindowFocused` 由宿主传入（无桌面插件依赖） |
| 桌面 / 平板工具栏 | `McToolBar(title:, leading:, actions:, overflowLabel:)` | 可放 `McSidebarShell.toolbar`、`Column` 或 Material `Scaffold.appBar`；`McToolBarCustomItem` 必须提供非空 `overflowItems`；`McToolBarIconButton(label:)` 的 label 用作提示和无障碍文案；`overflowLabel` 默认英文，中文 App 显式传“更多操作” |
| 自适应外壳 | `McAdaptiveNavigationShell(destinations:, selectedIndex:, onDestinationSelected:, pages:, toolbar:)` | 手机（`<768`）是 `CupertinoTabBar`，宽屏是 `McSidebarShell` + `McSidebar`；`destinations` 用 `McSidebarDestination`；内部已用 `IndexedStack` 保留各页状态；需要 `McBottomBar` 外观时手写 `isPhone ? McBottomBar(...) : McNavigationRail(...)` |
| 页面跳转 | `Navigator.of(context).push(McPageRoute<void>(title: ..., builder: (_) => ...))` | 支持边缘右滑返回、HIG 视差、减弱动效自动淡入；不要用 `MaterialPageRoute` / `CupertinoPageRoute` |
| 页面内标签 | `McTabBar` / `McTabBar.controlled` | 见 6.4 |

---

## 12. 动效、触觉与无障碍

### 12.1 动效

- 库内组件的按压、入场、弹出、转场、触觉都已内置并遵循系统减少动态效果，**优先直接用组件**，不要自己再加 `AnimatedContainer` / `Transform.scale`。
- 自定义动画必须使用 `McMotion` 的时长、曲线或弹簧，并处理减弱动态效果：

```dart
final reduce = McMotion.reduceMotionOf(context);
AnimatedContainer(
  duration: reduce ? Duration.zero : McMotion.standard,
  curve: McMotion.easeOut,
  // ...
);
```

- 常用令牌：时长 `fast` 120ms / `standard` 240ms / `medium` 320ms / `slow` 480ms；曲线 `easeOut`（入场）/ `easeIn`（退场）/ `defaultCurve`（状态变化）/ `curveE` / `curveX` / `curveM`；弹簧 `springA`–`springF`、`appleStandard`、`applePageCurve`；位移 `slideOffset`(8) / `cardSlideOffset`(12)；按下缩放 `pressScale`(0.98)。
- 需要打断当前动画并保留速度时用 `McMotion.springTo(controller, target, spring: ..., reduceMotion: reduce)`，不要把动画重置到起点。
- **嵌套入场**：`McMotionEntrance` 在一个内容区域只编排一层（最外层会自动跳过内层），不要在卡片和其子项上重复叠淡入。
- **列表入场**：用 `McAnimatedListItem(key: ValueKey(...), index: i, child: ...)`，错峰时长由 `McMotion` 控制；不要给长列表每一项都加入场动画。
- **骨架屏**：`McShimmerLoading(isLoading: ..., skeleton: const McListItemSkeleton(lines: 3), child: ...)`；减少动态效果或 `TickerMode` 关闭时自动停止。
- **果冻动效**：`McJellyPress` / `McJellyPop` 只在液态玻璃且未减弱动态时生效，不需要额外判断。
- 液态玻璃下不要用 `Opacity` 包玻璃（会丢模糊），用 `McGlassFadeTransition`。

### 12.2 触觉

| API | 用途 |
|-----|------|
| `McHaptics.selection()` | 选择变化、刻度、分段切换、菜单滑选 |
| `McHaptics.light()` | 开关切换、轻长按确认 |
| `McHaptics.medium()` | 触达边界、破坏性确认、下拉刷新 |
| `McHaptics.heavy()` | 深按 / 上下文菜单弹出 |

- 库组件已经触发对应触觉（`McSwitch`、`McSegmentedControl`、`McBottomBar`、`McPopoverMenu`、`McContextMenu`、`McSwipeAction` 等），**不要在回调里再调一次**，否则会双震动。
- 仅在自定义的、有明确语义的交互中使用 `McHaptics`；桌面端和 Web 会自动跳过。
- App 需要全局关闭时设 `McHaptics.enabled = false`（测试中也可用）。

### 12.3 无障碍

- **触控目标**：自定义可点击区域不小于 `McSpacing.minTouchTarget`（44pt）；优先用 `McListTile` / `McButton` / `McCheckbox` 等已满足的组件。
- **语义标签**：
  - 纯图标按钮提供 `semanticLabel`（例如 `Icon(CupertinoIcons.add, semanticLabel: '添加课程')`）或包 `Tooltip` / `Semantics(button: true, label: ...)`；`McToolBarIconButton(label: '新建', ...)` 自带。
  - `McCheckbox(semanticLabel: '同意用户协议')`、`McImagePickerGrid(addSemanticLabel: '添加图片', removeSemanticLabel: '移除图片')` 必填。
  - `McBottomBarItem(badge: '3', badgeSemanticLabel: '3 条未读')`。
  - `McSectionAction(label: '刷新')` 的 `label` 同时是朗读文案。
  - 自定义 `McLoading` 不传 `title` / `message` 时，确保父级有其他文字说明加载状态。
- **动态字号**：不要给含文字的行、按钮写死高度（用 `minHeight` / `Padding`）；支持系统字号缩放，`McSegmentedControl` 在字号过大时会自动回退到 Cupertino 版本。布局后请在放大字号下目测换行和截断。
- **对比度**：颜色一律用语义令牌，不要用低透明度文字承载重要信息；高对比度系统设置开启时液态玻璃会自动回退毛玻璃。
- **键盘 / 焦点**：`McAnimatedButton`、`McCheckbox`、`McToolBar`、`McPopoverMenu` 内置键盘焦点与操作；自写可点击元素用 `McAnimatedButton` 或 `FocusableActionDetector`，不要只挂 `GestureDetector`。
- **减少动态效果**：所有自定义动画按 `McMotion.reduceMotionOf(context)` 置零；`McPageRoute` / `McSheetRoute` / 对话框 / 列表入场已内置处理。
- **语义顺序**：不要把重要按钮藏进装饰性 `Stack`；图标和文字按钮合并语义用 `MergeSemantics`，避免读屏读两遍。

---

## 13. 异步、状态与生命周期

`luamris_ui` **零状态管理依赖**：状态、路由、网络、本地化都由 App 自己负责。推荐保持宿主已有的方案（`setState`、`ChangeNotifier`、Riverpod、Bloc 等均可）。

### 13.1 异步与 `context` 规则

```dart
// State 内：await 后先判断 mounted
final ok = await showMcConfirmDialog(context: context, message: '确定删除？');
if (ok != true || !mounted) return;
setState(() { ... });
McFeedback.showSuccess(context, message: '已删除');

// StatelessWidget / 普通回调内：用 context.mounted
Future<void> _onTap(BuildContext context) async {
  final result = await showMcInputDialog(context: context, title: '重命名');
  if (result == null || !context.mounted) return;
  McFeedback.showInfo(context, message: '已更新为 $result');
}
```

- 不要在 `await` 之前把 `BuildContext` 存进字段或闭包长期使用；每个异步回调结束时重新确认 `mounted` / `context.mounted`。
- 避免在 `build` 中触发弹层 / Toast；在 `onPressed`、`onTap`、`initState` 后的回调或 `addPostFrameCallback` 中触发。
- 多个并发请求时用请求序号 / `CancelableOperation` 防止旧结果覆盖新结果；页面销毁后不要再 `setState`。
- 释放资源：`TextEditingController`、`FocusNode`、`ScrollController`、`AnimationController`、`McSidebarController`、`Timer` 都在 `dispose` 中释放；`McSidebarController` 由 `State` 创建时也要 `dispose`。
- 列表项用稳定 `ValueKey(item.id)`（尤其 `McSwipeAction`、可编辑行、`McAnimatedListItem`），避免增删后状态错位与动画串行。
- 表单提交 / 删除等异步操作要有 loading + 防重复点击 + 失败提示（Toast 或 `McEmpty.retry`），成功后再更新本地状态。

### 13.2 本地化

- 库不内置多语言文案，以下默认值都是英文，中文 App 应显式传中文：
  - `showMcConfirmDialog(cancelText: '取消', confirmText: '确定')`
  - `showMcInputDialog(cancelText: '取消', confirmText: '确定')`
  - `showMcActionSheet(cancelText: '取消')`
  - `showMcBottomSheet(closeButtonSemanticLabel: '关闭')`
  - `McEmpty.retry(retryLabel: '重新加载')`
  - `McPageSearchConfig(placeholder: '搜索', cancelText: '取消')`
  - `McToolBar(backButtonLabel: '返回', overflowLabel: '更多操作')`
- `CupertinoApp` / `MaterialApp` 配置 `localizationsDelegates` 与 `supportedLocales`（`cupertino_ui` 需要 `CupertinoLocalizations` 才能显示中文日期选择器、模态栏标签等）。
- 日期 / 数字格式遵循 App 既有本地化方案，库不提供格式化工具。

---

## 14. AI 常见错误对照表

| ❌ 不推荐（AI 常犯） | ✅ 正确做法 | 原因 |
|----------------------|-------------|------|
| `import 'package:flutter/material.dart';` | `import 'package:material_ui/material_ui.dart';` | 与 `luamris_ui` 使用的类型不是同一套，主题 / 组件失效 |
| `Color(0xFFF2F2F7)`、`Color(0xFF007AFF)`、`Colors.grey` | `context.mc.groupedBackground` / `.primary` / `.secondaryLabel` | 暗色模式不跟随、破坏设计一致性 |
| `fontSize: 15`、`FontWeight.w600` 手写 | `context.mc.textBody` / `McTextStyles.subhead(context)` | 保持 HIG 字阶与行高 |
| `EdgeInsets.all(16)` 魔法数字 | `McSpacing.md`、`McSpacing.xl` | 8pt 网格一致 |
| `BorderRadius.circular(18)` | `context.mc.cardShape()` / `McRadii.cardBorder` | 平滑圆角与玻璃圆角一致 |
| `Scaffold(appBar: AppBar(title: ...), body: ...)` 搭页面 | `McPageScaffold(title: ..., child/slivers: ...)` | 自动处理大标题、滚动到顶栏下、安全区、宽屏居中 |
| `Column(children: [Card(child: ListTile(...)), ...])` | `McSection(children: [McListTile(...)])` | 分隔线对齐、圆角裁剪、17pt 行样式 |
| `Column(children: [TextField(...), ...])` | `McFormSection(children: [McField.text(...)])` | 自动分组行样式、验证、标签对齐 |
| `CupertinoSwitch` / `Switch` / `CupertinoButton` 重造样式 | `McSwitch` / `McButton.primary` | 液态玻璃与触觉反馈自动适配 |
| `showDialog(context: ..., builder: ...)` / `AlertDialog` | `showMcConfirmDialog` / `showMcDialog` | 统一样式，自动补全主题与玻璃 |
| `showCupertinoModalPopup` + `CupertinoActionSheet` | `showMcActionSheet` / `showMcBottomSheet` | 统一玻璃表面、键盘避让、主题捕获 |
| `ScaffoldMessenger.of(context).showSnackBar(...)` | `McFeedback.showSuccess/showError/showInfo` | 统一 Toast 样式与读屏播报 |
| `await McFeedback.showSuccess(...); Navigator.pop(...)` | 不等待 Toast，先更新状态 / 返回，再触发 Toast | Toast 插入后立即返回；等待也没有意义 |
| `showMcBottomSheet` 的 builder 里再加 `viewInsets.bottom` padding | 删除手动 padding（默认 `avoidKeyboard: true` 已处理） | 旧版逻辑会重复抬升 |
| `showMcActionSheet<PostAction?>` / 用 `null` 表示“清除”选项 | `showMcActionSheet<({PostAction? action})>` 或记录类型 | `null` 专指用户关闭，`T extends Object` |
| `await showMcConfirmDialog(...)` 后直接用 `context` / `setState` | 先 `if (confirmed != true) return;`，再 `if (!mounted) return;` | 弹窗期间页面可能已销毁 |
| `McCard.glass` 包整个表单 / 列表 | `McCard.flat` / `McSection` / `McFormSection` | 玻璃用于悬浮和短表面，长内容模糊成本高且可读性差 |
| 给 `McGlass` 里的内容再套 `Opacity` / `FadeTransition` | `McGlassFadeTransition` 或避免动画 | 液态玻璃在部分透明度下丢失模糊 |
| `McPopoverMenu(child: ListTile(onTap: ...))` | `McMenuTile` 或去掉 `child` 的 `onTap` | 触发器点击由菜单接管，避免双触发 |
| `showDialog` 里手写圆角白色容器 | `showMcDialog(content: ..., actions: [...])` | 自动玻璃和主题适配 |
| 自写 `AnimatedContainer(duration: 300ms)` 不看系统设置 | `McMotion.reduceMotionOf(context)` 判断置零 | 尊重“减弱动态效果” |
| `Navigator.push(MaterialPageRoute(...))` | `Navigator.push(McPageRoute(...))` | HIG 转场、边缘返回、减弱动效降级 |
| 页面里再包 `SafeArea` + `Padding(16)` | 交给 `McPageScaffold` | 重复留白，大标题位置错乱 |
| 在 `slivers:` 里直接放 `McSliverSection` 不加边距 | 外面包 `SliverPadding(padding: McResponsive.sliverPagePadding(context))` | `slivers` 模式不会自动加左右留白 |
| `McSwipeAction` 不传 `key` 或在 `McSection` 中保留圆角 | `key: ValueKey(item.id)`、`borderRadius: BorderRadius.zero` | 列表状态错乱 / 重排错位，卡片圆角重叠 |
| 使用 `withOpacity` | `withValues(alpha: ...)` | Flutter 已弃用 `withOpacity` |
| 把 `McGlassTheme`（或 CupertinoApp 的 `McThemeData.wrap`）放在 `home` 上 | 放在 App 的 `builder`（Navigator 之上） | 根 Overlay 的弹窗、菜单、Toast 读不到主题 / 玻璃样式 |
| 默认英文文案不处理 | 显式传中文 `cancelText` / `confirmText` 等 | 库不内置多语言 |

---

## 15. 交付前自检清单

AI 在交付 UI 改动前逐项确认：

**导入与主题**
- [ ] 没有出现 `package:flutter/material.dart` 或 `package:flutter/cupertino.dart`
- [ ] 应用根有 `McThemeData.wrap`（CupertinoApp）或 `McThemeData.materialTheme`（MaterialApp），且 `McGlassTheme` 在 `builder` 中
- [ ] 没有硬编码颜色 / 字号 / 圆角 / 间距；颜色、文字、阴影来自 `context.mc` / `McTextStyles` / `McSpacing` / `McRadii`
- [ ] 亮色与暗色下都检查过（`context.mc` 自动切换，无写死的深色 / 浅色值）

**页面与组件**
- [ ] 页面使用 `McPageScaffold`，未重复添加 `SafeArea` / 页面级 `Padding`
- [ ] 设置 / 列表用 `McSection` + `McListTile`；表单用 `McFormSection` + `McField`
- [ ] 交互控件使用 `Mc*` 组件而非原生控件重造
- [ ] 含文字的列表行 / 按钮没有写死高度（使用内边距或最小高度），大字号下不会溢出
- [ ] 长列表使用 `McSliverSection` 懒加载，并自行加了左右留白
- [ ] 图标按钮 / 勾选框 / 徽章 / 图片选择有语义标签
- [ ] 列表项有稳定 `key`；滑动 / 菜单操作有确认或可撤销路径

**反馈与弹层**
- [ ] 轻反馈用 `McFeedback.show*`，不 `await` 它做后续逻辑
- [ ] 危险操作使用 `showMcConfirmDialog(destructive: true)` 并检查返回值
- [ ] 弹层使用 `showMcBottomSheet` / `showMcSheet`，没有在 `builder` 里重复加键盘 padding
- [ ] 所有 `await` 之后使用 `context` / `setState` 前检查了 `mounted` / `context.mounted`
- [ ] 控制器与监听器已在 `dispose` 中释放
- [ ] 需要中文的默认文案已显式传入

**动效、布局与验证**
- [ ] 自定义动画使用 `McMotion` 并在 `reduceMotionOf` 为真时置零；没有嵌套多重入场
- [ ] 没有重复触发 `McHaptics`
- [ ] 在手机宽度与宽屏（≥768）下布局正常；需要时用了 `McResponsive` / `McTwoPane` / 自适应导航
- [ ] 表单 / 长文本在放大字号下不溢出
- [ ] 已运行 `flutter analyze`（以及项目已有测试）；改动复杂时补充了 widget test 或说明验证方式

---

## 16. 验证与测试

### 16.1 本仓库命令（与 CI 一致）

```bash
# 根目录
flutter pub get
(cd example && flutter pub get)
flutter analyze --no-pub
flutter test --no-pub

# 示例应用
cd example
flutter analyze --no-pub
flutter test --no-pub
```

### 16.2 接入 App 的建议验证步骤

1. `flutter analyze` 无警告；`flutter test` 通过。
2. 真机 / 模拟器检查：
   - 亮色 + 暗色；
   - 手机竖屏 + 平板 / 桌面宽度；
   - 系统字号放大；
   - 开启“减弱动态效果”；
   - iOS 26 真机上检查液态玻璃，iOS 26 以下或高对比度下检查毛玻璃回退。
3. 页面交互：进入 / 返回转场、下拉刷新、键盘避让、弹层返回值、错误重试、空态。

### 16.3 Widget 测试模板

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget wrapForTest(Widget child) => MaterialApp(
  theme: McThemeData.materialTheme(McColors.light),
  builder: (context, child) => McGlassTheme(
    style: McGlassStyle.frosted,
    child: child!,
  ),
  home: Scaffold(body: child),
);

testWidgets('页面渲染', (tester) async {
  McGlassTheme.debugLiquidSupportedOverride = false;
  addTearDown(() => McGlassTheme.debugLiquidSupportedOverride = null);

  await tester.pumpWidget(wrapForTest(const MyPage()));
  await tester.pumpAndSettle();
  expect(find.text('标题'), findsOneWidget);
});
```

- 测试中着色器滤镜不可用，液态玻璃一定回退毛玻璃；要专门测液态玻璃分支时用 `McGlassTheme.debugLiquidSupportedOverride = true`，并在 `tearDown` / `addTearDown` 中恢复 `null`。
- 弹层 / Toast 插入根 Overlay，测试里同样要把 `McGlassTheme` 放在 `MaterialApp.builder` 中，主题通过 `theme:` / `darkTheme:` 注入，与生产保持一致。
- 测试触觉时可将 `McHaptics.enabled = false`，避免依赖平台通道。

---

## 17. 参考资料

- [README.md](README.md)：项目总览与文档导航。
- [docs/getting-started.md](docs/getting-started.md)：安装、Cupertino / Material 完整接入模板与主题切换。
- [docs/components.md](docs/components.md)：页面、基础控件、分组与表单、弹层、滑动操作与菜单文档。
- [docs/glass-and-motion.md](docs/glass-and-motion.md)：液态玻璃、果冻动效、入场动画与骨架屏。
- [docs/navigation-and-layout.md](docs/navigation-and-layout.md)：手机底栏、平板侧栏、macOS 侧边栏与工具栏、响应式布局。
- [docs/design-tokens.md](docs/design-tokens.md)：颜色、字体、圆角、平滑圆角、阴影与装饰令牌表。
- [CHANGELOG.md](CHANGELOG.md)：版本变化与破坏性改动（例如 0.7.0 的 `McEmpty.description` 可空、`showMcBottomSheet` 键盘行为变化）。
- [lib/luamris_ui.dart](lib/luamris_ui.dart)：全部公开导出；判断 API 是否存在的第一入口。
- 示例应用：
  - [example/lib/main.dart](example/lib/main.dart)：CupertinoApp + 主题 / 玻璃 / 字号 / 主题色切换。
  - [example/lib/pages/showcase_page.dart](example/lib/pages/showcase_page.dart)：课表综合页（`McSection`、`McSwipeAction`、`McEventTile`、`showMcBottomSheet`、表单）。
  - [example/lib/pages/navigation_demo.dart](example/lib/pages/navigation_demo.dart)：`McPageScaffold`、`McTabBar`、`McPageRoute`、自适应导航。
  - [example/lib/pages/style_page.dart](example/lib/pages/style_page.dart)：令牌与样式。
- 各组件源码位于 `lib/src/`（`theme/`、`widgets/`、`navigation/`、`motion/`、`feedback/`、`responsive/`），公开类顶部均有使用说明。
- 设计 / 动效参考技能（`.agents/skills/`）：`apple-design`、`emil-design-eng`、`flutter-interaction-motion` 等。

<div align="center">

# luamris_ui

**Apple 风格 Flutter UI 组件库**

同时支持 Cupertino 与 Material · 原生亮暗模式 · iOS 26 液态玻璃自适应 · 零额外状态管理依赖

[![Version](https://img.shields.io/badge/version-v0.7.1-007AFF?style=flat-square)](https://github.com/LumarisTeam/luamris_ui/releases)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.47.7-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13.0-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![CI](https://img.shields.io/github/actions/workflow/status/LumarisTeam/luamris_ui/ci.yml?branch=main&style=flat-square&label=CI)](https://github.com/LumarisTeam/luamris_ui/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-MIT-34C759?style=flat-square)](LICENSE)

[特性亮点](#特性亮点) · [快速开始](#快速开始) · [示例应用](#示例应用) · [组件一览](#组件一览) · [文档目录](#文档目录) · [AI 接入指南](APP_DESIGN.md)

</div>

---

`luamris_ui` 为 LuamrisTeam 的课表、校园集市等 Flutter 应用提供一致的 Apple 设计语言与跨端交互体验。

## 特性亮点

- **液态玻璃与毛玻璃自适应**：在 iOS 26 及以上自动呈现边缘折射的液态玻璃效果，其他平台与高对比度模式无缝回退毛玻璃，支持通过 `McGlassTheme` 全局切换。
- **双框架开箱即用**：同时兼容 `CupertinoApp` 与 `MaterialApp`，零额外状态管理、路由或网络依赖。
- **单一设计令牌入口 `context.mc`**：颜色、字体、圆角（Apple 平滑圆角 squircle）、阴影与装饰统一由 `context.mc` 访问，深浅色自动跟随。
- **全端自适应导航与布局**：内置手机悬浮底栏、平板侧栏、macOS 侧边栏与工具栏，以及响应式双栏与居中容器。
- **克制且跟手的动效**：内置果冻按压与弹入、错峰列表入场、骨架屏闪光及触觉反馈，全部自动响应系统「减弱动态效果」。
- **内置 AI 开发规范**：附带完整的 [APP_DESIGN.md](APP_DESIGN.md)，让 AI 助手直接按最佳实践生成界面。

---

## 快速开始

### 1. 添加依赖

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

> [!IMPORTANT]
> 组件基于 `cupertino_ui` 与 `material_ui`，应用请直接依赖它们，不要混用 `package:flutter/material.dart` 或 `package:flutter/cupertino.dart`（两边的同名类型互不相通）。

### 2. 最小接入示例

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      builder: (context, child) => McThemeData.wrap(child: child!),
      home: McPageScaffold(
        title: '我的课表',
        child: McButton.primary(
          onPressed: () {},
          child: const Text('开始使用'),
        ),
      ),
    );
  }
}
```

> 完整的 `CupertinoApp` / `MaterialApp` 模板、深浅色切换、页面示例与 `context.mc` 用法，请参阅 **[快速上手与主题配置](docs/getting-started.md)**。

---

## 示例应用

仓库内置了完整的交互式画廊，可直接在真机或桌面端体验所有组件与视觉令牌：

```bash
cd example && flutter run
```

应用包含三个板块：**组件**（逐个演示交互控件）、**样式**（实时切换液态玻璃、深浅色、主题色与文字大小，并预览全部令牌）、**综合**（用组件库搭建的完整课表页）。

---

## 组件一览

| 分类 | 核心组件 | 文档 |
|------|----------|------|
| 页面与容器 | `McPageScaffold`、`McAppBar`、`McTabBar`、`McCard`、`McSection`、`McSliverSection` | [组件文档](docs/components.md) |
| 输入与展示 | `McButton`、`McField`、`McSwitch`、`McSlider`、`McCheckbox`、`McSearchField`、`McMenuTile`、`McCodeField`、`McListTile`、`McBadge`、`McEmpty`、`McLoading` | [组件文档](docs/components.md) |
| 反馈与弹层 | `showMcBottomSheet`、`showMcActionSheet`、`showMcConfirmDialog`、`showMcInputDialog`、`McFeedback`、`McPopoverMenu`、`McSwipeAction` | [弹出层与交互](docs/components.md#弹出层) |
| 玻璃与动效 | `McGlass`、`McGlassTheme`、`McJellyPress`、`McJellyPop`、`McMotion`、`McAnimatedCard`、`McShimmerLoading` | [液态玻璃与动效](docs/glass-and-motion.md) |
| 导航与桌面端 | `McBottomBar`、`McNavigationRail`、`McSidebarShell`、`McSidebar`、`McToolBar` | [导航与布局](docs/navigation-and-layout.md) |
| 响应式与令牌 | `McBreakpoints`、`McResponsive`、`McTwoPane`、`context.mc`、`McSmoothCorners` | [布局](docs/navigation-and-layout.md#响应式布局) · [设计令牌](docs/design-tokens.md) |

---

## 文档目录

| 文档 | 内容说明 |
|------|----------|
| [快速上手与主题配置](docs/getting-started.md) | 安装、Cupertino / Material 完整接入模板、页面示例、深浅色切换 |
| [组件文档](docs/components.md) | 页面脚手架、基础控件、分组与表单、弹层、左右滑动、下拉菜单与验证码 |
| [液态玻璃与动效](docs/glass-and-motion.md) | `McGlass` 玻璃表面、`McJellyPress`/`McJellyPop` 果冻动效、入场动画与骨架屏 |
| [导航与响应式布局](docs/navigation-and-layout.md) | 手机底栏、平板侧栏、macOS 侧边栏与工具栏、响应式断点与双栏布局 |
| [设计令牌](docs/design-tokens.md) | 颜色、字体、圆角、平滑圆角 `McSmoothCorners`、阴影与装饰令牌表 |
| [AI 接入最佳实践](APP_DESIGN.md) | 面向 AI 编程助手的硬性规范、组件选型速查、常见错误对照与自检清单 |
| [更新日志](CHANGELOG.md) | 版本迭代记录与迁移说明 |

---

## AI 助手接入

> [!TIP]
> 使用 AI 编程助手（Cursor、Claude Code、Copilot 等）接入 `luamris_ui` 时，请将 **[APP_DESIGN.md](APP_DESIGN.md)** 一并提供给 AI。文档包含导入边界、页面模板、常见错误对照与交付前自检清单，可显著提升生成代码的一次通过率。

---

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。

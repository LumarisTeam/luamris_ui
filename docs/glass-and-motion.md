# 液态玻璃与动效

> 返回 [README](../README.md) · 其它文档：[快速上手](getting-started.md) · [组件文档](components.md) · [导航与布局](navigation-and-layout.md) · [设计令牌](design-tokens.md)

---

## 目录

- [玻璃表面 — `McGlass`](#玻璃表面--mcglass)
- [果冻动效 — `McJellyPress` / `McJellyPop`](#果冻动效--mcjellypress--mcjellypop)
- [动效 — `McMotion` 与动画组件](#动效--mcmotion-与动画组件)

---

## 玻璃表面 — `McGlass`

`McGlass` 是悬浮控件共用的圆角玻璃表面，底栏、菜单、对话框、操作表、toast、底部弹层和 `McCard.glass` 都通过它绘制。

| 样式 | 效果 | 条件 |
|------|------|------|
| `McGlassStyle.liquid`（默认） | 液态玻璃，边缘折射 | iOS 26 及以上、支持着色器滤镜、未开启高对比度；不满足时自动用 `frosted` |
| `McGlassStyle.frosted` | 高斯模糊加半透明底色 | 所有平台 |

用 `McGlassTheme` 切换整个应用的样式。菜单、对话框和 Toast 位于根 Overlay，所以要放在 `builder` 里：

```dart
MaterialApp(
  builder: (context, child) =>
      McGlassTheme(style: McGlassStyle.frosted, child: child!),
);
```

`density` 控制液态玻璃的厚度：`regular` 适合只有图标和短标签的栏，`thick`（默认）适合带文字的面板，`sheet` 适合放列表和表单的弹层。普通内容卡片请用不透明的 `McCard.flat`。玻璃里再放玻璃时，内层会自动变成半透明填充。

盖在 WebView、原生地图等平台视图上的控件要用 `McGlassStyle.frosted`，着色器取不到它们的画面。用 `McGlassTheme` 包住页面即可，从该页打开的弹窗、菜单和 toast 会沿用。

---

## 果冻动效 — `McJellyPress` / `McJellyPop`

库内的按钮和弹出层已自带。自定义控件可以这样加：

```dart
McJellyPress(child: MyGlassButton()); // 按下胀开、跟手拉伸、松手回弹
McJellyPop(child: McGlass(radius: 24, child: content)); // 出现时过冲后落位
```

两者只在液态玻璃下生效，并遵循系统的「减弱动态效果」。

---

## 动效 — `McMotion` 与动画组件

克制的动效语言：曲线无过冲，按压轻、入场短，所有组件自动响应系统「减少动态效果」。

```dart
McAnimatedCard(child: YourCard())

ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => McAnimatedListItem(
    key: ValueKey(items[index].id),
    index: index,
    child: YourListTile(item: items[index]),
  ),
)

McShimmerLoading(
  isLoading: isLoading,
  skeleton: const McListItemSkeleton(lines: 3, hasTrailing: true),
  child: YourLoadedContent(),
)
```

骨架形状也可以单独组合使用；它们会使用当前主题的 `skeletonBase` 色。列表预设的 `lines` 控制文本占位行数，卡片预设只绘制占位形状，如需卡片背景可在 `McShimmerLoading` 外包裹卡片容器。预设宽度随父容器调整，适合窄栏布局。

| 类 | 说明 |
|------|------|
| `McMotion` | 时长、曲线、位移、缩放 token；`reduceMotionOf(context)` 判断系统设置 |
| `McMotionEntrance` | 一次性入场：淡入 + 位移 + 可选缩放，嵌套时由最外层统一编排 |
| `McAnimatedCard` | 卡片入场（240 ms，向上 12 logical px） |
| `McInteractiveCard` / `McHoverCard` | 按压反馈 / 桌面悬停轻微上浮 |
| `McAnimatedInteractiveCard` | 入场 + 按压反馈组合 |
| `McAnimatedButton` | 通用可操作区域：按压缩放、键盘 Enter / Space、焦点环 |
| `McFadeButton` / `McBounceButton` / `McScaleTapContainer` | 文本操作、兼容旧名、带装饰的可点容器 |
| `McAnimatedListItem` | 列表项错峰入场（每项 24 ms，上限 120 ms） |
| `McAnimatedListItemSlideLeft` / `McAnimatedListItemScale` | 左滑入场 / 缩放入场变体 |
| `McShimmerLoading` | 骨架屏闪光加载；离开加载态、减少动态效果或 `TickerMode` 关闭时停止 |
| `McSkeletonBox` / `McSkeletonCircle` / `McSkeletonLine` | 骨架屏基础形状 |
| `McListItemSkeleton` / `McCardSkeleton` | 预设列表行 / 卡片骨架 |

> 一个内容区域只编排一层入场，避免嵌套淡入叠加；`McMotionEntrance` 会自动跳过内层。

# 设计令牌（Design Tokens）

> 返回 [README](../README.md) · 其它文档：[快速上手](getting-started.md) · [组件文档](components.md) · [液态玻璃与动效](glass-and-motion.md) · [导航与布局](navigation-and-layout.md)

所有 Token 通过 `context.mc.xxx` 统一访问，亮/暗自动适配。

---

## 目录

- [颜色 `context.mc.xxx`](#颜色-contextmcxxx)
- [字体 `context.mc.textXxx`](#字体-contextmctextxxx)
- [圆角 `context.mc.radiusXxx`](#圆角-contextmcradiusxxx)
- [平滑圆角 — `McSmoothCorners`](#平滑圆角--mcsmoothcorners)
- [阴影 `context.mc.shadowXxx`](#阴影-contextmcshadowxxx)
- [装饰 `context.mc.xxxDecoration()`](#装饰-contextmcxxxdecoration)

---

## 颜色 `context.mc.xxx`

### Accent（强调色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.primary` | `#007AFF` | `#0A84FF` | 主色调（iOS 系统蓝） |
| `.primarySoft` | `#007AFF` × 12% | `#0A84FF` × 15% | 主色软背景（选中 chip、图标底色） |
| `.primaryForeground` | `#FFFFFF` | `#FFFFFF` | 主色上的文字/图标 |

### Surface（表面色）

表面、填充和边框用不带色相的中性灰，亮度与对应的 iOS 系统灰相同。系统灰（如 `#F2F2F7`）偏蓝，放在中性的页面底色上会让整页泛蓝。

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.background` | `#FFFFFF` | `#000000` | 应用背景 |
| `.groupedBackground` | `#F8F8F8` | `#000000` | 分组页面背景（`McPageScaffold` 默认） |
| `.card` | `#FFFFFF` | `#1C1C1C` | 卡片 / 浮层背景 |
| `.cardOverlay` | `#FFFFFF` × 70% | `#EBEBEB` × 12% | 悬浮/按压叠层 |
| `.cardForeground` | `#000000` | `#FFFFFF` | 卡片上的文字 |
| `.secondary` | `#F2F2F2` | `#2C2C2C` | 分组 / 次要背景 |
| `.secondaryForeground` | `#000000` | `#FFFFFF` | 次要背景上的文字 |
| `.muted` | `#EFEFEF` | `#242424` | 三级背景 |
| `.surfaceRaised` | `#F2F2F2` | `#2C2C2C` | 抬升表面 |
| `.surfaceMuted` | `#EFEFEF` | `#242424` | 内嵌控件表面 |
| `.surfaceSunken` | `#E5E5E5` | `#3A3A3A` | 凹陷表面 / 轨道 |

### Text（文字色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.foreground` | `#000000` | `#FFFFFF` | 正文 / 主要文字 |
| `.secondaryLabel` | `#3C3C43` × 60% | `#EBEBF5` × 60% | 说明文字 |
| `.tertiaryLabel` | `#3C3C43` × 30% | `#EBEBF5` × 30% | 占位符 / 禁用文字 |
| `.quaternaryLabel` | `#3C3C43` × 18% | `#EBEBF5` × 18% | 最淡文字 |
| `.inverseLabel` | `#FFFFFF` | `#000000` | 反色文字 |

### Divider（分隔色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.separator` | `#3C3C3C` × 20% | `#545454` × 20% | 分割线（半透明细线） |
| `.border` | `#E5E5E5` | `#3A3A3A` | 细边框 |
| `.borderStrong` | `#D1D1D1` | `#545454` | 强边框 / 拖拽条 |
| `.input` | `#EFEFEF` | `#242424` | 输入框背景 |

### Semantic（语义色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.success` | `#34C759` | `#30D158` | 成功 / 正向 |
| `.successSoft` | `#34C759` × 12% | `#30D158` × 15% | 成功色软背景 |
| `.warning` | `#FF9500` | `#FF9F0A` | 警告 / 注意 |
| `.warningSoft` | `#FF9500` × 12% | `#FF9F0A` × 15% | 警告色软背景 |
| `.destructive` | `#FF3B30` | `#FF453A` | 错误 / 危险 |
| `.dangerSoft` | `#FF3B30` × 12% | `#FF453A` × 15% | 危险色软背景 |
| `.hot` | `#FF7A00` | `#FF7A00` | 热门 / 趋势 |

### Accent palette（多色板）

`indigo`、`purple`、`pink`、`cyan`、`yellow`，每个都有对应的 `...Soft` 软背景，亮/暗值取自 iOS 系统色板。

```dart
context.mc.indigo;      // #5856D6 / #5E5CE6
context.mc.indigoSoft;  // 12% / 15%
```

### Effects（效果色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.onAccent` | `#FFFFFF` | `#FFFFFF` | 强调色上的文字 |
| `.selectionFill` | `#787878` × 12% | `#787878` × 20% | 列表选中 / 按压背景 |
| `.shadowColor` | `#000000` × 10% | 透明 | 卡片阴影 |
| `.skeletonBase` | `#EBEBEB` | `#2C2C2C` | 骨架屏底色 |
| `.skeletonHighlight` | `#F4F4F4` | `#3A3A3A` | 骨架屏高光 |

> iOS 风格别名也可用：`.appBackground`、`.cardBackground`、`.label`、`.danger`。
> `context.mc.mutedForeground` 作为 `secondaryLabel` 的语义别名仍可用。

---

## 字体 `context.mc.textXxx`

| Token | 字号 | 字重 | 行高 | 用途 |
|------|------|------|------|------|
| `.textHero` | 32 | w800 | 1.2 | 大标题 |
| `.textTitle` | 24 | w700 | 1.25 | 页面标题 |
| `.textSection` | 18 | w700 | 1.3 | 区块标题 |
| `.textBody` | 16 | normal | 1.5 | 正文 |
| `.textMuted` | 14 | normal | 1.4 | 说明文字 |
| `.textLabel` | 12 | w600 | - | 标签 / 徽章 |

> 也提供静态方法 `McTextStyles.hero(context)`、`McTextStyles.body(context)` 等。

---

## 圆角 `context.mc.radiusXxx`

| Token | 值 | 用途 |
|-------|-----|------|
| `.radiusXs` | 4 | 极小元素 |
| `.radiusSm` | 8 | 小组件 |
| `.radiusMd` | 12 | 头像、图片 |
| `.radiusLg` | 16 | 大控件 |
| `.radiusXl` | 24 | 对话框（保持原玻璃风格） |
| `.radiusXxl` | 32 | 大面积表面 |
| `.radiusPill` | 999 | 徽章、chip |
| `.radiusControl` | 8 | 图标容器、行内控件 |
| `.radiusNavigation` | 12 | 按钮、输入框、分段控件 |
| `.radiusPanel` | 16 | 大面板 |
| `.radiusCard` | 18 | 卡片、分组列表、列表行 |
| `.radiusTile` | 22 | 仪表盘大图块 |
| `.radiusSheetTop` | 18 | 底部弹层顶部圆角 |
| `.radiusHandle` | 2.5 | 拖拽条 |
| `.radiusIndicator` | 2 | 指示条 |

> 也提供静态常量 `McRadii.sm`、`McRadii.card`、`McRadii.cardBorder` 等。

---

## 平滑圆角 — `McSmoothCorners`

卡片、按钮、列表行、输入框、弹出层都使用 Apple 风格的平滑圆角（squircle）：

```dart
McSmoothCorners.shape(McRadii.cardBorder); // SmoothRectangleBorder
McSmoothCorners.clip(
  borderRadius: McRadii.cardBorder,
  child: child,
);
```

默认平滑度 `0.8`；存在可见描边或圆角 ≤ 12 时自动使用 `0.6`。对话框刻意保持普通 24px 圆角，以维持原有玻璃拟态外观。

---

## 阴影 `context.mc.shadowXxx`

| Token | 说明 |
|-------|------|
| `.shadowCard` | 默认卡片阴影 — 柔和模糊，微弱偏移 |
| `.shadowNone` | 无阴影（空列表） |

---

## 装饰 `context.mc.xxxDecoration()`

| 方法 | 说明 |
|------|------|
| `.cardDecoration()` | 标准卡片背景 + 细边框 |
| `.mutedDecoration()` | 次要背景（无边框） |
| `.glassDecoration()` | 毛玻璃表面 |
| `.pillDecoration()` | 药丸形容器 |

> 也提供静态方法 `McDecorations.card(context)`、`McDecorations.glass(context)` 等。

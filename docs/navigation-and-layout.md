# 导航与响应式布局

> 返回 [README](../README.md) · 其它文档：[快速上手](getting-started.md) · [组件文档](components.md) · [液态玻璃与动效](glass-and-motion.md) · [设计令牌](design-tokens.md)

---

## 目录

- [底栏 — `McBottomBar`](#底栏--mcbottombar)
- [平板侧栏 — `McNavigationRail`](#平板侧栏--mcnavigationrail)
- [macOS 侧边栏](#macos-侧边栏)
- [macOS 工具栏](#macos-工具栏)
- [响应式布局](#响应式布局)

---

## 底栏 — `McBottomBar`

手机端底栏。液态玻璃下是悬浮胶囊，否则是贴底的全宽毛玻璃栏，随 `McGlassTheme` 切换。配合 `extendBody: true` 使用，页面从 `MediaQuery.paddingOf(context).bottom` 取底部留白。

```dart
Scaffold(
  extendBody: true,
  body: currentPage,
  bottomNavigationBar: McBottomBar(
    items: const [
      McBottomBarItem(
        icon: Icon(CupertinoIcons.house),
        selectedIcon: Icon(CupertinoIcons.house_fill),
        label: '首页',
      ),
      McBottomBarItem(icon: Icon(CupertinoIcons.person), label: '我的'),
    ],
    selectedIndex: selectedIndex,
    onItemSelected: (index) => setState(() => selectedIndex = index),
  ),
)
```

再次点按已选中的项也会触发 `onItemSelected`，可用来回到顶部或返回根页面。

`McBottomBarItem.badge` 在图标右上角显示角标：空字符串是红点，其他文字是小胶囊。用 `badgeSemanticLabel` 提供朗读文字，例如 `'3 条未读'`。

---

## 平板侧栏 — `McNavigationRail`

图标在上、文字在下的窄侧栏，与 `McBottomBar` 用同一组 `items` 和回调，可以按宽度切换。侧栏已经占住左侧安全区，旁边的页面要去掉这一侧的内边距：

```dart
Row(
  children: [
    McNavigationRail(
      items: items,
      selectedIndex: index,
      onItemSelected: select,
    ),
    Expanded(
      child: MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        child: page,
      ),
    ),
  ],
)
```

当前页面不在 `items` 里时，`selectedIndex` 传 `-1`。

---

## macOS 侧边栏

从 `ios_club_app` 提取，保留 34px 导航行、20px 图标、5px 选中圆角和 Apple 字体。组件不依赖窗口插件、路由或状态管理。

```dart
McSidebarShell(
  sidebar: McSidebar(
    items: const [
      McSidebarDestination(icon: Icons.home_outlined, selectedIcon: Icons.home, label: '首页'),
      McSidebarDestination(icon: Icons.calendar_month, label: '课表'),
    ],
    selectedIndex: selectedIndex,
    onItemSelected: (index) => setState(() => selectedIndex = index),
    isWindowFocused: isWindowFocused,
    bottom: McSidebarUserTile(
      title: username,
      subtitle: '个人资料',
      leading: const Icon(Icons.account_circle, size: 24),
      onTap: openProfile,
    ),
  ),
  child: currentPage,
)
```

`McSidebarShell` 需要父级提供有限宽高（例如页面主体或 `SizedBox`），默认宽度 220，可通过 `initialWidth` / `minWidth` / `maxWidth` 调整。向左拖至最小宽度之外 90px 会收起，从左边缘向右拖可展开。

`McSidebar` 也可单独放进固定宽度容器；`selectedIndex: -1` 表示不选中。`top` / `bottom` 可放自定义内容，`backgroundColor` 可覆盖背景，导航项支持可选的 `selectedIcon` 与 `badge`。`McSidebarUserTile` 的 `subtitle` / `leading` / `onTap` 均可省略。窗口焦点由应用通过 `isWindowFocused` 传入，用户名、登录状态、本地化和导航也由应用提供。

---

## macOS 工具栏

`McToolBar` 参考 [macos_ui ToolBar](https://pub.dev/documentation/macos_ui/latest/macos_ui/ToolBar-class.html) 的交互结构，使用现有 Mc 主题，默认高 52px。支持标题、自动返回按钮、亮暗主题、标签、禁用 / 选中态、悬停提示、下拉菜单和窄窗口溢出菜单。

```dart
// 在 State 中创建，并在 dispose 中调用 sidebarController.dispose()。
final sidebarController = McSidebarController();

// build 中：
McSidebarShell(
  controller: sidebarController,
  sidebar: yourSidebar,
  toolbar: McToolBar(
    title: const Text('全部文档'),
    overflowLabel: '更多操作',
    leading: McToolBarIconButton(
      label: '切换侧边栏',
      icon: const Icon(CupertinoIcons.sidebar_left),
      onPressed: sidebarController.toggle,
    ),
    actions: [
      McToolBarIconButton(
        label: '新建',
        icon: const Icon(CupertinoIcons.add),
        onPressed: createDocument,
      ),
      const McToolBarSpacer(spacerUnits: 0.5),
      McToolBarPullDownButton(
        label: '排序',
        icon: const Icon(CupertinoIcons.sort_down),
        items: [
          McToolBarMenuItem(label: '按名称', onSelected: sortByName),
          McToolBarMenuItem(label: '按时间', onSelected: sortByDate),
        ],
      ),
    ],
  ),
  child: currentPage,
)
```

| 组件 / 参数 | 说明 |
|------|------|
| `McToolBar` | 可独立放入 `Column`、Material `Scaffold.appBar` 或 `McSidebarShell.toolbar`；需有限宽度 |
| `McToolBarIconButton` | `onPressed: null` 禁用；`showLabel` 在图标下显示文字，`selected` 显示选中态 |
| `McToolBarPullDownButton` | `items` 接收带回调的 `McToolBarMenuItem`；支持禁用项、图标和危险操作色 |
| `McToolBarSpacer` | `spacerUnits × 32px` 的分组间隔，不出现在溢出菜单 |
| `McToolBarCustomItem` | `width` + `child` 放搜索框等控件；须提供非空 `overflowItems`，确保窄窗口仍能使用对应操作 |
| `McSidebarController` | `show()` / `hide()` / `toggle()`；通过 `isVisible` 和监听器读取显隐状态，拖动收起也同步通知 |
| `leadingWidth` | leading 区域宽度（默认 40），并排放两个导航按钮时可设为 80 |
| `titleWidth` / `centerTitle` | 标题期望宽度（默认 150）和居中显示；空间不足时压缩标题 |
| `height` / `backgroundColor` / `dividerColor` | 高度、背景和底部分割线；`enableBlur` 启用 Flutter 背景模糊 |
| `isWindowFocused` | 窗口失焦时淡化标题，由宿主传入 |
| `onBackgroundPanStart` / `onBackgroundDoubleTap` | 标题及空白区域的拖拽 / 双击回调，可接窗口移动和缩放；导航按钮与操作按钮保留自身手势 |
| `automaticallyImplyLeading` | 默认在可返回的路由上提供返回按钮；`leading` 可覆盖，`backButtonLabel` 可本地化 |
| `overflowLabel` | 更多操作按钮的悬停提示与无障碍文案，默认英文，可传入本地化文本 |

操作从右向左移入溢出菜单；下拉按钮的操作在溢出菜单里显示为「分组 / 操作」。菜单支持方向键切换、Enter / Space 执行、Esc 或点击外部关闭，窗口尺寸变化时关闭。大字号可配合提高 `height` 使用。

工具栏绘制在 Flutter 内容区，原生标题栏、红黄绿窗口按钮和窗口拖拽由宿主处理。`McSidebarShell.toolbar` 位于右侧内容顶部，与侧边栏并排；`example` 的「组件 → macOS 工具栏」页面演示了完整组合。

---

## 响应式布局

| 类 | 说明 |
|------|------|
| `McBreakpoints` | 断点：`tablet` = 768，`desktop` = 1100 |
| `McResponsive` | `isPhone` / `isTablet` / `isDesktop`、内容宽度、padding |
| `McResponsiveCenter` | 居中 + 最大宽度 + 响应式 padding |
| `McResponsiveSliverPadding` | Sliver 版响应式居中 |
| `McTwoPane` | 双栏布局：手机堆叠，宽屏并排 |

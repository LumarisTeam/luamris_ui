# 组件文档

> 返回 [README](../README.md) · 其它文档：[快速上手](getting-started.md) · [液态玻璃与动效](glass-and-motion.md) · [导航与布局](navigation-and-layout.md) · [设计令牌](design-tokens.md)

---

## 目录

- [页面](#页面)
- [按钮 — `McButton`](#按钮--mcbutton)
- [其他输入控件](#其他输入控件)
- [卡片 — `McCard`](#卡片--mccard)
- [标签 — `McBadge`](#标签--mcbadge)
- [列表与统计](#列表与统计)
- [分组 — `McSection`](#分组--mcsection)
- [状态 — `McEmpty` / `McLoading`](#状态--mcempty--mcloading)
- [表单 — `McField`](#表单--mcfield)
- [头像与图片](#头像与图片)
- [弹出层](#弹出层)
- [元素左右滑动](#元素左右滑动)
- [下拉菜单 — `McPopoverMenu`](#下拉菜单--mcpopovermenu)
- [共享验证码组件](#共享验证码组件)

---

## 页面

| 组件 | 说明 |
|------|------|
| `McPageScaffold` | 全页脚手架，`CupertinoApp` 和 `MaterialApp` 都能用。内容滚到 `McAppBar` 下方并延伸到屏幕底边，内边距自动包含顶栏和安全区；支持大标题 / 紧凑标题、下拉刷新、内嵌搜索、底部固定栏和宽屏居中，默认背景 `groupedBackground` |
| `McPageScaffold.builder` | 给自带滚动容器的页面用，例如标签页；把顶栏和安全区高度传给 `bodyBuilder` |
| `McAppBar` | 顶栏：液态玻璃下按钮悬浮在玻璃胶囊里，否则是整条毛玻璃；`isMainPage: true` 时标题靠左、没有返回键 |
| `McPageHeader` | 跟着内容滚动的主页面页头，与 `isMainPage` 的 `McAppBar` 对齐 |
| `McTabBar` | 放在 `McAppBar.bottom` 的标签栏，跟随 `TabController` |
| `McTabBar.controlled` | 选中项由页面自己保存的标签栏：可横向滚动，标签数量可以随时变化，`trailing` 可放转圈或重试按钮 |
| `McSliverCenter` | 放在最后一个 sliver，把加载态或空态居中在剩余空间里，不会被底栏顶偏 |
| `McStatusBarBlur` | 没有固定顶栏的页面用它虚化状态栏下方的内容 |
| `McPlatformViewScope` | 包住含 WebView 或原生地图的页面，浮层改用毛玻璃 |

---

## 按钮 — `McButton`

| 构造 | 说明 |
|------|------|
| `.primary(onPressed:, child:)` | 实心主按钮，禁用自动变灰 |
| `.secondary(onPressed:, child:)` | 次要按钮，muted 背景 |
| `.ghost(onPressed:, child:)` | 透明按钮，仅文字 |
| `.danger(onPressed:, child:)` | 红色危险操作按钮 |

`icon` 在文字前加图标，`loading: true` 换成转圈并忽略点按，`expand: true` 占满可用宽度。液态玻璃下实心按钮是胶囊形，否则是圆角矩形。

---

## 其他输入控件

| 组件 | 说明 |
|------|------|
| `McSwitch` | 开关 |
| `McSlider` | 滑块，参数与 Material `Slider` 相同，支持 `divisions` |
| `McCheckbox` | 圆形勾选框，44pt 触控区域，用 `semanticLabel` 提供朗读文字 |
| `McSearchField` | 搜索框 |
| `McMenuTile` | “标题 + 当前值 + 箭头”的选择行，点开是 `McPopoverMenu`；可放进 `McSection` 和 `McFormSection`，支持 `placeholder` 和 `loading` |
| `McImagePickerGrid` | 选图网格：缩略图、删除按钮和添加格，按格子大小解码；选图、权限和上传由应用处理 |

都随 `McGlassTheme` 切换外观。

---

## 卡片 — `McCard`

| 构造 | 说明 |
|------|------|
| `.glass(child:)` | 毛玻璃卡片，内置 `BackdropFilter` |
| `.elevated(child:, onPressed:)` | 标准卡片 + 阴影，可点击 |
| `.flat(child:, onPressed:)` | 卡片 + 边框，无阴影 |
| `.grouped(child:)` | 零内边距分组卡片，用于承载 `McListTile` 设置列表 |

---

## 标签 — `McBadge`

| 构造 | 说明 |
|------|------|
| `McBadge(child:)` / `.neutral(child:)` | 默认/中性徽章 |
| `.success(child:)` | 绿色成功标签 |
| `.warning(child:)` | 橙色警告标签 |
| `.error(child:)` | 红色错误标签 |

---

## 列表与统计

| 组件 | 说明 |
|------|------|
| `McListTile` | 列表行：标题 + 副标题 + leading / trailing，支持内置水波反馈、点击、长按、选中、禁用、内建 chevron、自定义圆角与文字样式 |
| `McStatChip` | 图标 + 文字统计 chip（点赞数、浏览数等） |

---

## 分组 — `McSection`

外观与 SwiftUI 的 `Section`（iOS 26 inset grouped）一致：标题 17pt 半粗、次要文字色，与行内文字左对齐；分隔线从上一行的**文字**开始，图标多大都能对齐。

```dart
McSection(
  header: const Text('配置'),
  trailing: McSectionAction(
    icon: CupertinoIcons.arrow_2_circlepath,
    label: '刷新',
    loading: isRefreshing,
    onPressed: refresh,
  ),
  footer: const Text('每天自动更新一次。'),
  children: [
    McListTile(
      leading: const Icon(CupertinoIcons.bell, size: 20),
      title: const Text('通知'),
      showChevron: true,
      onTap: openNotifications,
    ),
    const McListTile(title: Text('禁用项'), enabled: false),
  ],
);
```

| 组件 | 说明 |
|------|------|
| `McSection` | 标题、卡片、分隔线和脚注；高度为 0 的行不画分隔线 |
| `McSectionHeader` | 只要标题行时用，例如标题下面是卡片网格 |
| `McSectionAction` | 标题行右侧的主题色按钮：传 `icon` 显示图标，否则显示 `label` 文字 |
| `McSliverSection` | 懒加载版本，用在 `CustomScrollView` 里显示很长的列表 |
| `McSeparatorAnchor` | 自定义行用它包住文字，分隔线就从这里开始；`McListTile`、`McEventTile` 已内置 |

`McCard.groupedList` 是没有标题的 `McSection`，`McFormSection` 在它的基础上统一表单标签宽度。分组内的 `McListTile` 默认直角（由卡片裁剪）、标题 17pt。

---

## 状态 — `McEmpty` / `McLoading`

| 构造 | 说明 |
|------|------|
| `McEmpty.placeholder(icon:, title:)` | 空状态：图标 + 标题，`description` 和 `action` 可选 |
| `McEmpty.retry(title:, onRetry:)` | 错误重试状态，自动带重试按钮 |
| `McLoading(title:, message:)` | 转圈加文字，`compact: true` 时文字在右侧；读屏会播报文字 |

`McEmpty` 默认带玻璃卡片，放在卡片里或整页居中时传 `card: false`。

```dart
McPageScaffold(
  title: '消息',
  slivers: const [McSliverCenter(child: McLoading(title: '正在加载'))],
);
```

---

## 表单 — `McField`

| 构造 | 说明 |
|------|------|
| `.text(placeholder:, validator:)` | 文本输入框，内建验证、错误提示、最大长度 |
| `.password(placeholder:, validator:)` | 密码框，带 👁 可见性切换 |

---

## 头像与图片

| 组件 | 说明 |
|------|------|
| `McAvatar` | 圆形头像，接收任意 `ImageProvider`，没有图片时显示首字母 |
| `McNetworkImage` | 带占位和失败图标的图片，接收任意 `ImageProvider`；磁盘缓存由传入的 provider 决定，大图请外包 `ResizeImage` |

---

## 弹出层

| 函数 | 说明 |
|------|------|
| `showMcBottomSheet` | 悬浮毛玻璃底部弹层：四周留白、全圆角、顶部手柄与关闭按钮；手机滑入，平板居中；自动避让键盘 |
| `showMcActionSheet<T>()` | 操作表，返回所选项的值；传 `selectedValue` 时是带勾选的单选 |
| `McFeedback.showInfo()` | 信息 Toast（蓝色），3 秒消失 |
| `McFeedback.showSuccess()` | 成功 Toast（绿色），3 秒消失 |
| `McFeedback.showError()` | 错误 Toast（红色），3 秒消失 |
| `McFeedback.confirm()` | 确认对话框（旧入口），返回 `true` / `false` / `null` |
| `showMcConfirmDialog()` | 增强确认框：标题、内容、危险样式、自定义按钮文案 |
| `showMcInputDialog()` | 输入框对话框，返回 `String?`，支持密码、初始值、键盘类型 |
| `showMcDialog<T>()` | 通用多操作对话框，支持任意返回值、异步回调、`autoPop` |

所有对话框沿用同一套玻璃表面（`McGlass`）和圆角按钮。

Toast 同时只显示一条，新的会替换旧的。`McFeedback.show*` 在 Toast 出现后立即返回，不等它消失。

### 底部弹层 — `showMcBottomSheet`

`showMcBottomSheet` 默认是悬浮卡片样式：左右及底部各 8 的留白，四角统一 24 圆角，顶部带拖拽手柄。传 `showCloseButton: true` 可在左上角显示圆形关闭按钮；不需要手柄传 `showHandle: false`；要恢复贴底样式传 `floating: false`。

```dart
showMcBottomSheet(
  context: context,
  builder: (ctx) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('分享到', style: ctx.mc.textSection),
      // ...
    ],
  ),
);
```

手机端传入 `detents` 可启用多档高度。顶部手柄拖动时弹层跟手伸缩，慢拖松手后吸附到最近一档，快滑时吸附到滑动方向的下一档。从最低档继续下拉可关闭。

```dart
showMcBottomSheet(
  context: context,
  detents: const [0.35, 0.6, 0.85],
  initialDetentIndex: 1,
  scrollable: true,
  builder: (ctx) => const Text('拖动顶部手柄调整高度'),
);
```

档位按从小到大传入，取值大于 0 且不超过 0.85。每档高度以扣除安全区和留白后、再受 `maxHeight` 限制的可用高度为基准。最高档贴合屏幕两侧和底部，安全区留白移入弹层内部。显式设置的 `bottomInset` 继续为底栏预留空间。

`initialDetentIndex` 从 0 开始，默认打开最低档。`scrollable: true` 让超出当前档位的内容可以独立滚动。

`showMcBottomSheet` 会升到键盘上方，`builder` 里读到的 `viewInsets.bottom` 为 0，不用再自己加内边距。要自己处理键盘时传 `avoidKeyboard: false`。

### 对话框 — `showMcConfirmDialog` / `showMcInputDialog`

```dart
final ok = await showMcConfirmDialog(
  context: context,
  title: '删除确认',
  message: '此操作无法撤销，确定要删除吗？',
  cancelText: '取消',
  confirmText: '删除',
  destructive: true,
);

final name = await showMcInputDialog(
  context: context,
  title: '修改昵称',
  hintText: '请输入昵称',
  cancelText: '取消',
  confirmText: '保存',
);
```

### 操作表 — `showMcActionSheet`

```dart
final action = await showMcActionSheet(
  context: context,
  title: '帖子',
  options: const [
    McActionSheetOption(value: PostAction.share, label: '分享'),
    McActionSheetOption(
      value: PostAction.delete,
      label: '删除',
      isDestructive: true,
    ),
  ],
);
```

返回 `null` 只表示用户关掉了操作表，所以选项的值不能是 `null`；需要“不选”这一项时，用记录类型包一层，例如 `({Tag? tag})`。取消按钮的文字默认取 `CupertinoLocalizations`，也可以传 `cancelText`。

需要自定义行时，用 `showCupertinoModalPopup` 搭配 `McActionSheet` / `McActionSheetAction`，参数与 `CupertinoActionSheet` 相同，不支持液态玻璃时自动显示 Cupertino 版本。

---

## 元素左右滑动

用 `McSwipeAction` 包裹列表行或卡片。右滑露出 `leftActions`，左滑露出 `rightActions`（始终指物理左右方向），可只配置一侧。滑动默认只展开按钮，点击按钮才执行回调并收起；删除、确认和数据更新由业务方处理。
传 `allowLeftFullSwipe` / `allowRightFullSwipe: true` 后，滑过行宽的 `fullSwipeThreshold`（默认 60%）再松手，会直接执行最外侧的操作。

```dart
McSwipeAction(
  key: ValueKey(item.id),
  leftActions: [
    McSwipeActionItem(
      label: '已读',
      icon: CupertinoIcons.check_mark,
      onPressed: () => markRead(item),
    ),
  ],
  rightActions: [
    McSwipeActionItem(
      label: '删除',
      icon: CupertinoIcons.trash,
      isDestructive: true,
      onPressed: () => confirmDelete(item),
    ),
  ],
  child: McListTile(title: Text(item.title)),
)
```

支持 `enabled`、`actionWidth`、`borderRadius` 和颜色配置。父级需提供有限宽度；建议每侧 1–2 个按钮。点击展开后的内容或组件外部可收起。读屏可直接调用语义操作，无需滑动；开启减少动态效果时松手直接吸附。

---

## 下拉菜单 — `McPopoverMenu`

iOS 原生菜单风格的下拉列表。基于 `OverlayEntry` + `CompositedTransformTarget` / `CompositedTransformFollower` 实现，菜单会跟随触发控件移动。

- 点击触发控件在附近弹出，点击外部或选中后关闭
- 下方空间不足时自动翻到上方；左右越界时自动翻转 / 平移；空间过小时内部可滚动
- 支持选中勾选、危险项、禁用项、图标
- 展开后按住滑动可预览高亮，松手选中；移出菜单或滑到禁用项时松手不提交。长列表优先滚动，滚动松手不会误选
- 启用 `openOnLongPress` 后，可从入口长按展开并连续滑入选项，松手选中
- 菜单宽度、圆角、背景、阴影、动画均可自定义
- `matchTriggerWidth` 让菜单与触发控件等宽，适合下拉选择框

```dart
int _term = 0;

McPopoverMenu<int>(
  items: const [
    McPopoverMenuItem(value: 0, label: '第一学期'),
    McPopoverMenuItem(value: 1, label: '第二学期', icon: CupertinoIcons.calendar),
    McPopoverMenuItem(value: 2, label: '第三学期'),
  ],
  selectedValue: _term,
  matchTriggerWidth: true,
  // 可选：自定义外观 / 动画
  // width: 240,
  // radius: McRadii.card,
  // backgroundColor: context.mc.card.withValues(alpha: 0.92),
  // animationDuration: const Duration(milliseconds: 200),
  onSelected: (value) => setState(() => _term = value),
  child: const MyTrigger(),
);
```

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `items` | — | `McPopoverMenuItem<T>` 列表 |
| `selectedValue` | `null` | 选中项的值，用于勾选图标与选中底色 |
| `matchTriggerWidth` | `false` | 菜单宽度等于触发控件宽度 |
| `width` | `224` | 菜单宽度（`matchTriggerWidth` 为 true 时忽略） |
| `radius` | `McRadii.card` | 菜单圆角 |
| `backgroundColor` | 半透明卡片色 | 菜单背景 |
| `barrierColor` | 透明 | 菜单后方的遮罩色 |
| `shadows` | 柔和投影 | 自定义阴影 |
| `offset` | `Offset(0, 8)` | 与触发控件的间距；`dx` 会在限制到屏幕内之前先做水平微调 |
| `alignment` | `start` | 水平对齐：`start` / `center` / `end` |
| `showCheckmark` | `true` | 选中项是否显示勾选图标 |
| `animationDuration` | `170ms` | 打开 / 关闭动画时长 |
| `animationCurve` | `easeOutCubic` | 打开 / 关闭动画曲线 |
| `openOnTap` | `true` | 点击触发控件是否打开菜单 |
| `openOnLongPress` | `false` | 长按触发控件是否打开菜单 |
| `onOpenChanged` | — | 打开 / 开始关闭时回调，可用于旋转箭头 |

> `child` 是触发控件本身，请不要再给它挂 `onTap`；菜单的 `GestureDetector` 会接管点击。

---

## 共享验证码组件

`McCodeField` 提供单输入源的六位数字验证码（3 + 3）、自动填充、长按粘贴和移动焦点框。

```dart
McCodeField(
  controller: codeController,
  onCompleted: verifyCode,
  semanticLabel: '六位验证码',
);
```

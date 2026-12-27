# luamris_ui

> Apple 风格 Flutter UI 组件库，同时支持 **Material** 与 **Cupertino** 应用框架，原生亮色 / 暗色模式。
>
> 为 LuamrisTeam 的课表、校园集市等 Flutter App 提供一致的设计语言。

---

## 安装

```yaml
# pubspec.yaml
dependencies:
  luamris_ui:
    git:
      url: https://github.com/LumarisTeam/luamris_ui
      ref: v0.7.0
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

---

## 示例应用

```bash
cd example && flutter run
```

底部导航分三部分：**组件**逐个演示，**样式**切换液态玻璃、深浅色、主题色和文字大小并列出全部令牌，**综合**用这些组件拼成一个课表页面。在「样式」里的改动对整个示例即时生效。

---

## 组件

### 页面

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


### 按钮 — `McButton`

| 构造 | 说明 |
|------|------|
| `.primary(onPressed:, child:)` | 实心主按钮，禁用自动变灰 |
| `.secondary(onPressed:, child:)` | 次要按钮，muted 背景 |
| `.ghost(onPressed:, child:)` | 透明按钮，仅文字 |
| `.danger(onPressed:, child:)` | 红色危险操作按钮 |

`icon` 在文字前加图标，`loading: true` 换成转圈并忽略点按，`expand: true` 占满可用宽度。液态玻璃下实心按钮是胶囊形，否则是圆角矩形。

### 其他输入控件

| 组件 | 说明 |
|------|------|
| `McSwitch` | 开关 |
| `McSlider` | 滑块，参数与 Material `Slider` 相同，支持 `divisions` |
| `McCheckbox` | 圆形勾选框，44pt 触控区域，用 `semanticLabel` 提供朗读文字 |
| `McSearchField` | 搜索框 |
| `McMenuTile` | “标题 + 当前值 + 箭头”的选择行，点开是 `McPopoverMenu`；可放进 `McSection` 和 `McFormSection`，支持 `placeholder` 和 `loading` |
| `McImagePickerGrid` | 选图网格：缩略图、删除按钮和添加格，按格子大小解码；选图、权限和上传由应用处理 |

都随 `McGlassTheme` 切换外观。

### 卡片 — `McCard`

| 构造 | 说明 |
|------|------|
| `.glass(child:)` | 毛玻璃卡片，内置 `BackdropFilter` |
| `.elevated(child:, onPressed:)` | 标准卡片 + 阴影，可点击 |
| `.flat(child:, onPressed:)` | 卡片 + 边框，无阴影 |
| `.grouped(child:)` | 零内边距分组卡片，用于承载 `McListTile` 设置列表 |

### 标签 — `McBadge`

| 构造 | 说明 |
|------|------|
| `McBadge(child:)` / `.neutral(child:)` | 默认/中性徽章 |
| `.success(child:)` | 绿色成功标签 |
| `.warning(child:)` | 橙色警告标签 |
| `.error(child:)` | 红色错误标签 |

### 列表 & 统计

| 组件 | 说明 |
|------|------|
| `McListTile` | 列表行：标题 + 副标题 + leading / trailing，支持内置水波反馈、点击、长按、选中、禁用、内建 chevron、自定义圆角与文字样式 |
| `McStatChip` | 图标 + 文字统计 chip（点赞数、浏览数等） |

### 分组 — `McSection`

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

### 状态 — `McEmpty` / `McLoading`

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

### 表单 — `McField`

| 构造 | 说明 |
|------|------|
| `.text(placeholder:, validator:)` | 文本输入框，内建验证、错误提示、最大长度 |
| `.password(placeholder:, validator:)` | 密码框，带 👁 可见性切换 |

### 头像 & 图片

| 组件 | 说明 |
|------|------|
| `McAvatar` | 圆形头像，接收任意 `ImageProvider`，没有图片时显示首字母 |
| `McNetworkImage` | 带占位和失败图标的图片，接收任意 `ImageProvider`；磁盘缓存由传入的 provider 决定，大图请外包 `ResizeImage` |

### 玻璃表面 — `McGlass`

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

### 果冻动效 — `McJellyPress` / `McJellyPop`

库内的按钮和弹出层已自带。自定义控件可以这样加：

```dart
McJellyPress(child: MyGlassButton()); // 按下胀开、跟手拉伸、松手回弹
McJellyPop(child: McGlass(radius: 24, child: content)); // 出现时过冲后落位
```

两者只在液态玻璃下生效，并遵循系统的「减弱动态效果」。

### 弹出层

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

`showMcBottomSheet` 会升到键盘上方，`builder` 里读到的 `viewInsets.bottom` 为 0，不用再自己加内边距。要自己处理键盘时传 `avoidKeyboard: false`。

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

### 元素左右滑动

用 `McSwipeAction` 包裹列表行或卡片。右滑露出 `leftActions`，左滑露出
`rightActions`（始终指物理左右方向），可只配置一侧。滑动默认只展开按钮，点击按钮才执行回调并收起；删除、确认和数据更新由业务方处理。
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

### 下拉菜单 — `McPopoverMenu`

iOS 原生菜单风格的下拉列表。基于 `OverlayEntry` +
`CompositedTransformTarget` / `CompositedTransformFollower` 实现，菜单会跟随触发控件移动。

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

### 动效 — `McMotion` 与动画组件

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

### 底栏 — `McBottomBar`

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

### 平板侧栏 — `McNavigationRail`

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

### macOS 侧边栏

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

### macOS 工具栏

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

### 响应式布局

| 类 | 说明 |
|------|------|
| `McBreakpoints` | 断点：`tablet` = 768，`desktop` = 1100 |
| `McResponsive` | `isPhone` / `isTablet` / `isDesktop`、内容宽度、padding |
| `McResponsiveCenter` | 居中 + 最大宽度 + 响应式 padding |
| `McResponsiveSliverPadding` | Sliver 版响应式居中 |
| `McTwoPane` | 双栏布局：手机堆叠，宽屏并排 |


### 共享验证码组件

`McCodeField` 提供单输入源的六位数字验证码（3 + 3）、自动填充、长按粘贴和移动焦点框。

```dart
McCodeField(
  controller: codeController,
  onCompleted: verifyCode,
  semanticLabel: '六位验证码',
);
```

---

## Design Tokens

所有 Token 通过 `context.mc.xxx` 统一访问，亮/暗自动适配。

### 颜色 `context.mc.xxx`

#### Accent（强调色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.primary` | `#007AFF` | `#0A84FF` | 主色调（iOS 系统蓝） |
| `.primarySoft` | `#007AFF` × 12% | `#0A84FF` × 15% | 主色软背景（选中 chip、图标底色） |
| `.primaryForeground` | `#FFFFFF` | `#FFFFFF` | 主色上的文字/图标 |

#### Surface（表面色）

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

#### Text（文字色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.foreground` | `#000000` | `#FFFFFF` | 正文 / 主要文字 |
| `.secondaryLabel` | `#3C3C43` × 60% | `#EBEBF5` × 60% | 说明文字 |
| `.tertiaryLabel` | `#3C3C43` × 30% | `#EBEBF5` × 30% | 占位符 / 禁用文字 |
| `.quaternaryLabel` | `#3C3C43` × 18% | `#EBEBF5` × 18% | 最淡文字 |
| `.inverseLabel` | `#FFFFFF` | `#000000` | 反色文字 |

#### Divider（分隔色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.separator` | `#3C3C3C` × 20% | `#545454` × 20% | 分割线（半透明细线） |
| `.border` | `#E5E5E5` | `#3A3A3A` | 细边框 |
| `.borderStrong` | `#D1D1D1` | `#545454` | 强边框 / 拖拽条 |
| `.input` | `#EFEFEF` | `#242424` | 输入框背景 |

#### Semantic（语义色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.success` | `#34C759` | `#30D158` | 成功 / 正向 |
| `.successSoft` | `#34C759` × 12% | `#30D158` × 15% | 成功色软背景 |
| `.warning` | `#FF9500` | `#FF9F0A` | 警告 / 注意 |
| `.warningSoft` | `#FF9500` × 12% | `#FF9F0A` × 15% | 警告色软背景 |
| `.destructive` | `#FF3B30` | `#FF453A` | 错误 / 危险 |
| `.dangerSoft` | `#FF3B30` × 12% | `#FF453A` × 15% | 危险色软背景 |
| `.hot` | `#FF7A00` | `#FF7A00` | 热门 / 趋势 |

#### Accent palette（多色板）

`indigo`、`purple`、`pink`、`cyan`、`yellow`，每个都有对应的 `...Soft` 软背景，亮/暗值取自 iOS 系统色板。

```dart
context.mc.indigo;      // #5856D6 / #5E5CE6
context.mc.indigoSoft;  // 12% / 15%
```

#### Effects（效果色）

| Token | 亮色 | 暗色 | 用途 |
|-------|------|------|------|
| `.onAccent` | `#FFFFFF` | `#FFFFFF` | 强调色上的文字 |
| `.selectionFill` | `#787878` × 12% | `#787878` × 20% | 列表选中 / 按压背景 |
| `.shadowColor` | `#000000` × 10% | 透明 | 卡片阴影 |
| `.skeletonBase` | `#EBEBEB` | `#2C2C2C` | 骨架屏底色 |
| `.skeletonHighlight` | `#F4F4F4` | `#3A3A3A` | 骨架屏高光 |

> iOS 风格别名也可用：`.appBackground`、`.cardBackground`、`.label`、`.danger`。
> `context.mc.mutedForeground` 作为 `secondaryLabel` 的语义别名仍可用。

### 字体 `context.mc.textXxx`

| Token | 字号 | 字重 | 行高 | 用途 |
|------|------|------|------|------|
| `.textHero` | 32 | w800 | 1.2 | 大标题 |
| `.textTitle` | 24 | w700 | 1.25 | 页面标题 |
| `.textSection` | 18 | w700 | 1.3 | 区块标题 |
| `.textBody` | 16 | normal | 1.5 | 正文 |
| `.textMuted` | 14 | normal | 1.4 | 说明文字 |
| `.textLabel` | 12 | w600 | - | 标签 / 徽章 |

> 也提供静态方法 `McTextStyles.hero(context)`、`McTextStyles.body(context)` 等。

### 圆角 `context.mc.radiusXxx`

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

### 平滑圆角 — `McSmoothCorners`

卡片、按钮、列表行、输入框、弹出层都使用 Apple 风格的平滑圆角（squircle）：

```dart
McSmoothCorners.shape(McRadii.cardBorder); // SmoothRectangleBorder
McSmoothCorners.clip(
  borderRadius: McRadii.cardBorder,
  child: child,
);
```

默认平滑度 `0.8`；存在可见描边或圆角 ≤ 12 时自动使用 `0.6`。对话框刻意保持普通 24px 圆角，以维持原有玻璃拟态外观。

### 阴影 `context.mc.shadowXxx`

| Token | 说明 |
|-------|------|
| `.shadowCard` | 默认卡片阴影 — 柔和模糊，微弱偏移 |
| `.shadowNone` | 无阴影（空列表） |

### 装饰 `context.mc.xxxDecoration()`

| 方法 | 说明 |
|------|------|
| `.cardDecoration()` | 标准卡片背景 + 细边框 |
| `.mutedDecoration()` | 次要背景（无边框） |
| `.glassDecoration()` | 毛玻璃表面 |
| `.pillDecoration()` | 药丸形容器 |

> 也提供静态方法 `McDecorations.card(context)`、`McDecorations.glass(context)` 等。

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

## License

MIT

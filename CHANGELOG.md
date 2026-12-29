# Changelog

## 0.7.1

### Fixed

- `showMcBottomSheet` 根据设备顶部安全区限制弹层高度，手机上至少留出 40 点。长列表的拖动条会避开灵动岛，内部的 `SafeArea` 也不会重复添加顶部空白。
- `McCodeField` 和 `McSwipeAction` 在宿主应用缺少 Cupertino 本地化资源时使用默认文案。

### Changed

- 更新快速上手指南，补充设计规范、导航布局、玻璃效果和动效文档。

## 0.7.0

### Added

- `showMcActionSheet` / `McActionSheetOption`：一次调用弹出操作表并返回所选的值，支持单选勾选、图标和危险操作。
- `McLoading`、`McSliverCenter`：加载态，以及把加载态或空态居中在页面剩余空间里的 sliver。
- `McMenuTile`：“标题 + 当前值 + 箭头”的选择行。
- `McImagePickerGrid`：选图网格，按格子大小解码，删除按钮有 44pt 触控区。
- `McNavigationRail`：平板用的窄侧栏，与 `McBottomBar` 共用 `McBottomBarItem`。
- `McBottomBarItem.badge` / `badgeSemanticLabel`：底栏和侧栏图标的角标。
- `McTabBar.controlled`：不需要 `TabController` 的横向滚动标签栏。
- `McEmpty.card`：设为 `false` 去掉玻璃卡片；`description` 改为可选。
- `McSwipeAction` 新增 `allowLeftFullSwipe` / `allowRightFullSwipe`（默认 `false`）和 `fullSwipeThreshold`：开启后滑到底松手直接执行最外侧的操作。
- `showMcBottomSheet` 新增 `avoidKeyboard`，`McScrollEdge` 新增 `fallbackBuilder`。

### Changed

- `McFeedback.show*`：Toast 出现后立即返回，不再等它消失（此前超过 3 秒）；同时只显示一条，新的替换旧的，并由读屏播报。
- `showMcBottomSheet`：默认避让键盘，`builder` 里的 `viewInsets.bottom` 为 0，此前手动加的内边距不会重复生效，可以删除。
- `McStatusBarBlur`：毛玻璃样式下，页面静止时不再模糊，`IndexedStack` 等同时保留多个列表的页面需要各放一个；显示时各层共用一次背景读取（Impeller）。
- `McScrollEdge`：外层没有 `Scaffold` 时始终显示；页面已经滚动或列表为 `reverse: true` 时也能正确显示。
- `McEmpty.description` 的类型由 `String` 改为 `String?`，直接读取该字段的代码需要处理空值。

### Fixed

- `McCodeField`：在 `cupertino_ui` 的 `CupertinoApp` 里长按粘贴时报错。
- `McPageScaffold`：大标题页下拉刷新结束时触发断言；`child` 不再随滚动逐帧重绘。
- `McFeedback.confirm`：不传按钮文字时显示空白按钮。
- `McPopoverMenu`、`McToolBarPullDownButton`、`McPageRoute` 和 `McSheetRoute`：动画对象没有释放；液态玻璃菜单里滑动时不再重建所有行。
- `McSwipeAction`：点击其他位置时，已收起的行不再启动动画。
- `McAnimatedButton`：键盘焦点框不再被不透明的内容挡住。
- `McTabBar`：在没有 Material 文案的 `CupertinoApp` 里也能单独使用。
- README 的快速上手示例无法编译。

## 0.6.2

### Fixed

- `McPageScaffold` / `McAppBar` / `McScrollEdge`：大标题模式在非液态玻璃（毛玻璃）且页面未滚动时隐藏顶栏毛玻璃背景，避免下方大标题向上渗出灰影；开始滚动后平滑淡入。
- `McListTile`：修复在 `McSection` 分组内带副标题的行仍强制使用 `14pt` 上下内边距的问题，统一为有副标题时 `10pt`、无副标题时 `14pt`。

## 0.6.1

### Fixed

- `McContextMenu`：未使用液态玻璃时，长按打开的预览不再响应卡片自身的点击和焦点。

## 0.6.0

iOS 26 及以上默认使用液态玻璃，其他设备保持毛玻璃或 Cupertino 外观。要全部保留毛玻璃，用 `McGlassTheme(style: McGlassStyle.frosted)` 包住应用。

### Added

- `McBottomBar`：手机端底栏，液态玻璃下是悬浮胶囊，否则是贴底的全宽毛玻璃栏；长标签自动缩小。
- `McGlass` / `McGlassTheme`：统一的玻璃表面与样式开关。
- `McJellyPress` / `McJellyPop` / `McJellyTransform`：果冻动效，按下胀开、跟手拉伸、松手回弹，出现时过冲后落位。开启「减弱动态效果」后停用。
- `McActionSheet` / `McActionSheetAction`：参数与 `CupertinoActionSheet` 相同的玻璃操作表。
- `McSwitch`、`McSlider`、`McCheckbox`、`McSearchField`、`McGlassActionGroup`（顶栏按钮胶囊）、`McScrollEdge`（顶部渐进模糊，内容滚到页头下方才出现）。
- `McSection` / `McSectionHeader` / `McSectionAction`：与 SwiftUI `Section` 外观一致的分组列表，分隔线自动从上一行的文字开始；自定义行用 `McSeparatorAnchor` 标出文字位置，很长的列表用 `McSliverSection` 懒加载。
- `McPopoverMenu.liftChild`：打开菜单时浮起触发控件并虚化页面；`McPopoverMenuItem.isDefault` 加粗标签；`enableHapticFeedback` 关闭触觉反馈。
- `McPageScaffold.builder`：给自带滚动容器的页面用；`McPageScaffold` 新增 `titleWidget`、`onBackPressed`、`actions`、`bottom`、`bottomNavigationBar` 和 `keyboardDismissBehavior`。
- `McPageHeader`、`McTabBar`、`McFrostedBar`、`McStatusBarBlur` 和 `McPlatformViewScope`。
- `McAppBar.leading`：替换返回键。
- `McButton` 新增 `icon`、`loading` 和 `expand` 参数。
- `McGlassTheme.cardRadiusOf` 和 `McRadii.liquidCard`：手绘卡片可与 `McCard` 保持相同圆角。

### Changed

- `McPopoverMenu`、对话框、toast、`showMcBottomSheet`、桌面与平板端的 `showMcSheet`、`McSegmentedControl`、`McAppBar` 和 `McCard.glass` 支持液态玻璃。
- `McButton` 在液态玻璃下改为胶囊形，禁用时显示中性底色；`McCard` 默认圆角改为 26。
- `McButton`、`McAnimatedButton` 在液态玻璃下按压时胀开回弹；玻璃表面上的次要按钮和输入框改用半透明填充，边界更清楚。
- `McColors` 的表面、填充、边框、分割线和骨架屏颜色改为同亮度的中性灰（如 `#F2F2F7` → `#F2F2F2`、`#1C1C1E` → `#1C1C1C`），界面不再泛蓝；文字色和强调色不变。
- `McCard.groupedList` 和 `McFormSection` 改用 `McSection` 的样式：标题 17pt 半粗，分隔线对齐文字且右侧留边；分隔线直接绘制，不再是 `Divider` 组件。
- 分组内的 `McListTile` 默认直角、标题 17pt、上下内边距 14；`borderRadius` 改为可空。`McEventTile` 左右内边距从 20 改为 16。
- `McPageScaffold` 改用 `McAppBar`：液态玻璃下按钮悬浮在玻璃胶囊里，大标题滚走后淡入顶栏；放进 `MaterialApp` 时文字不再变成红色大字。`previousPageTitle`、`alwaysShowMiddle`、`transitionBetweenRoutes` 和 `automaticBackgroundVisibility` 不再起作用，已标记弃用。
- `McBottomBar` 的选中色跟随 `McColors.primary`，此前固定为蓝色；毛玻璃样式的 `McSlider` 现在能在卡片上看清未填充的轨道。
- `McListTile` 的 `trailing` 最多占屏幕宽度的一半，过长的文字会换行。
- 示例应用改为「组件 / 样式 / 综合」三个标签。
- `McAppBar` 默认带毛玻璃背景，设 `translucent: false` 或 `backgroundColor` 可去掉；新增 `isMainPage` 和 `showBottomBorder`，`centerTitle` 改为可空。传入 `onBackPressed` 时根页面也会显示返回键，用 `showBackButton: false` 隐藏。
- `McPopoverMenu` 在液态玻璃下，手指上下滑动时高亮块在行间滑动并拉伸回弹，面板随手指倾斜。
- `McContextMenu` 在液态玻璃下改用玻璃菜单：长按后不松手即可滑到选项上选中，背景遮罩为中性色。
- `McMotion.reduceMotionOf` 现在也识别 iOS 的「减弱动态效果」，此前只识别 Android。
- 新增依赖 `liquid_glass_widgets` 1.33.0（锁定精确版本），它的着色器会打进所有平台的安装包。

### Fixed

- `McAppBar`：根页面上弹出对话框时不再冒出返回键；`preferredSize` 现在包含 `bottom` 的高度。

## 0.5.7

### Added

- `McSwipeAction`：列表行与卡片左右滑动操作，滑动只露出按钮、点击才执行；支持长按菜单、语义操作与减少动态效果。
- `McFormSection` / `McFormRow`：Apple HIG 分组表单，内含 `McField` 自动切换为无边框分组样式，支持统一标签列宽。
- `McContextMenu`：Cupertino 上下文菜单预览与锚定次要点按操作。
- `McSegmentedControl`：基于 `CupertinoSlidingSegmentedControl` 的主题化分段控件，带选择触觉反馈。
- `McEventTile`：日程、课程、考试等事件列表行，含色条与结构化元数据。
- `McSheetRoute` / `showMcSheet`：手机端原生卡片式模态页，平板与桌面端居中玻璃窗口。
- `McAdaptiveNavigationShell`：按窗口宽度在底部 TabBar 与侧边栏之间自动切换。
- `McPageRoute`：遵循 Apple HIG 推入/返回物理的页面路由，支持减少动态效果。
- `McHaptics`：统一的四级触觉反馈助手，仅在移动端触发。
- `McSpacing`：Apple 8 点网格间距与结构化布局令牌。
- 新增 Cupertino HIG 示例页。

### Changed

- 加入动效，并统一各交互组件的触觉反馈。
- `McCard` 改为平面样式。
- `McField` 与 `McFormRow` 调整最小高度和内边距。
- `McPopoverMenu` 支持按住滑动预览高亮与长按展开连续选择；`McSegmentedControl` 的 `thumbColor` 更适应背景。
- `McPopoverMenu` 与 `McSheetRoute` 改进系统填充与滚动控制。

## 0.5.6

### Changed

- 按 flutter-interaction-motion 规范统一交互动效。`McMotion` 新增曲线 `curveE` / `curveX` / `curveM`、弹簧 `springA` / `springB` / `springC` / `springD` / `springF`，以及可保留当前值与速度的 `McMotion.springTo`。
- `McPopoverMenu`：以触发器中心在菜单近边的投影为缩放原点，面板用弹簧 B 缩放 0.94→1 并位移 4 px，行按 22 ms 错开模糊淡入，退出走 X 曲线 110 ms；中途关闭再打开从当前位置继续。
- `McMenu`、`McToolBar` 弹出菜单、`showMcDialog` 系列：进入 E 170 ms，退出 X 110 ms；工具栏菜单沿锚点缩放。**默认动画曲线与时长有变化**，调用方参数保持不变。
- `McAnimatedButton`（含 `McInteractiveCard`、`McHoverCard`、可点击 `McCard`）：按压缩放改用弹簧 A，可中断；`McCard.onPressed` 不再使用 `CupertinoButton`，按压为缩放 0.985 加透明度 0.92。
- `McSidebar`：选中框改为单个滑动框，用弹簧 B 移动，快速切换时从当前位置继续。
- `McAnimatedListItem` 系列与 `McAnimatedCard` 默认曲线改为 E。
- `McField`：边框色 M 130 ms 过渡，错误文案以 Y 6→0 淡入并展开高度。
- `McFeedback` toast：进入 Y 6→0 淡入 150 ms，3 秒后 X 110 ms 淡出再移除。
- `McBadge`：背景与文字色 M 130 ms 过渡；`McBottomSheet` 关闭按钮按压缩放。

### Added

- `McRollingText`：仅滚动变化的字符，数值按增减方向滚动；`McStatChip` 的数字已使用它。
- Add `McCodeField`: grouped six-digit input, native editing/autofill and paste menu, spring focus ring, per-digit motion, validation, and reduced motion.

### Fixed

- `McAnimatedButton`：点击后页面被销毁时不再在回调后访问已失效的上下文。

### Migration

- 依赖 `McAnimatedButton` 内部 `AnimatedScale` 的测试需改为读取 `Transform` 的缩放。
- 依赖 `McSidebar` 每行 `Container.decoration` 判断选中色的测试，需改为检查滑动选中框的位置与颜色。
- 开启系统“减少动态效果”时，上述动效直接显示终态。

## 0.5.5

### Changed

- `McListTile` 的可点击行改为内置水波反馈，支持点击、长按及亮暗主题。
- 水波按平滑圆角裁剪，选中背景绘制在水波下方；在 `CupertinoApp` 和不透明卡片中也可直接使用。
- 保持现有构造参数兼容，禁用状态与尾部独立控件的交互不变。
- `McAppBar` 的自动返回按钮使用 Cupertino 返回箭头。

### Migration

- 移除调用方额外包裹的 `InkWell` / 点击代理，直接使用 `McListTile.onTap` 与 `onLongPress`，避免重复反馈。
- 分组列表使用 `McCard.grouped`，并为行设置 `borderRadius: BorderRadius.zero`，由卡片统一裁剪外侧圆角。

## 0.5.4

### Fixed

- 解决 McCard.grouped 绘制问题

## 0.5.3

### Added

- 更新骨架屏和 McCard

## 0.5.1

### Added

- `McSidebar` / `McSidebarDestination`：macOS 风格侧边栏，支持亮暗主题、窗口焦点配色、键盘操作、徽标与自定义顶部 / 底部。
- `McSidebarUserTile`：通过参数接收用户文案、头像和点击回调。
- `McSidebarShell` / `McSidebarController`：默认 220px、可在 180–280px 间拖拽的侧边栏布局，支持收起、重新展开和显隐状态监听。
- `McToolBar`：默认 52px 的工具栏，支持标题、自动返回、亮暗主题、背景模糊、窄窗口溢出菜单，以及用于窗口移动和缩放的标题 / 空白区域手势回调。
- `McToolBarIconButton` / `McToolBarPullDownButton` / `McToolBarMenuItem` / `McToolBarSpacer` / `McToolBarCustomItem`：支持标签、禁用 / 选中态、自定义控件和键盘菜单操作。
- `McSidebarShell.toolbar` 与 `controller` 参数，用于组合工具栏和侧边栏；`McToolBar.leadingWidth` 支持并排放置多个导航按钮。
- example 新增侧边栏、工具栏组合演示，包含显隐切换、搜索、排序和溢出操作。

### Fixed

- 底部弹层的文档和间距测试与已有的左右 / 底部 8px 留白保持一致，保留现有视觉样式。

## 0.5.0

### Added

- **动效模块**：从光序应用迁入，公开 API 统一使用 `Mc` 前缀。
  - `McMotion`：统一时长、曲线、位移、缩放 token，以及 `McMotion.reduceMotionOf(context)`。
  - `McMotionEntrance`：一次性入场（淡入 + 位移 + 可选缩放），自动跳过嵌套入场，响应系统「减少动态效果」。
  - `McAnimatedCard` / `McInteractiveCard` / `McHoverCard` / `McAnimatedInteractiveCard`。
  - `McAnimatedButton` / `McBounceButton` / `McFadeButton` / `McScaleTapContainer`，支持键盘 Enter / Space 激活与主题色焦点环。
  - `McAnimatedListItem` / `McAnimatedListItemSlideLeft` / `McAnimatedListItemScale`，列表项错峰入场。
  - `McShimmerLoading`，以及 `McSkeletonBox` / `McSkeletonCircle` / `McSkeletonLine` / `McListItemSkeleton` / `McCardSkeleton`。
- 骨架屏颜色读取 `context.mc.skeletonBase` / `skeletonHighlight`，自动跟随亮暗模式。

## 0.4.1

### Added

- **`McPopoverMenu`** 新增 `openOnTap` 与 `openOnLongPress`：
  - `openOnTap`（默认 true）控制点击触发控件是否打开菜单。
  - `openOnLongPress`（默认 false）控制长按是否打开菜单。
  - 长按模式下不会抢走触发控件自身的点击 / 双击手势，适合「点击跳转、长按弹菜单」的场景。

### Changed

- `showMcBottomSheet` 悬浮态左右留白从 16 收紧到 4，更接近截图中的卡片效果；底部留白保持 12。
- `showMcBottomSheet` 的 `showCloseButton` 默认值从 true 改为 false，关闭按钮改为按需开启。

## 0.4.0

### Added

- **`McPopoverMenu` / `McPopoverMenuItem`**：iOS 原生菜单风格的下拉列表。基于 `OverlayEntry` + `CompositedTransformTarget` / `CompositedTransformFollower` 实现，菜单会跟随触发控件定位。
  - 点击触发控件在附近弹出；点击菜单外部或选中选项后自动关闭。
  - 下方空间不足时自动翻到上方；左右越界时自动翻转 / 平移；空间过小时菜单内部可滚动。
  - 支持选中状态、勾选图标、危险项、禁用项与前置图标。
  - 可自定义宽度、圆角、背景色、遮罩色、阴影、间距、对齐方式、动画时长与曲线。
  - `matchTriggerWidth` 让菜单与触发控件等宽，适合下拉选择框。
  - `onOpenChanged` 可在打开 / 开始关闭时同步箭头等触发控件视觉。
- **`showMcBottomSheet` 悬浮卡片样式**：手机端默认四周留白（左 / 右 16、底部 12）、四角 24 圆角、抬起阴影，视觉上不再贴底；平板 / 桌面仍为居中对话框。
  - 新增 `showCloseButton`（默认 true）与 `onClose`：左上角圆形关闭按钮，默认关闭弹层。
  - 新增 `floating`（默认 true）：传 false 可恢复旧的贴底样式。
  - `showHandle` 默认值改为 true（顶部拖拽手柄）。
  - `bottomInset` 仍然生效：传底部菜单栏高度时弹层停在其上方。

### Changed

- `showMcBottomSheet` 默认外观从贴底弹层改为悬浮卡片，并默认显示手柄与关闭按钮。需要旧样式的调用方传 `floating: false`，需要隐藏手柄 / 关闭按钮的传 `showHandle: false` / `showCloseButton: false`。

## 0.3.4

### Added

- `showMcBottomSheet` 新增 `bottomInset` 参数（默认 0）。手机上传入底部菜单栏高度后，弹层会停在菜单栏上方而不是把它盖住；此时四角都改成圆角，因为它不再贴底。平板 / 桌面上该参数无效。

## 0.3.3

### Added

- `showMcBottomSheet` 的拖拽手柄现在真的可用：手机上按住顶部手柄向下拖动时弹层跟手位移，拖过 96pt 或松手速度超过 700 px/s 即收回，否则弹回原位。手柄热区是整条 28pt 高的区域，比原本 5pt 的小横条好按。

### Fixed

- `showMcBottomSheet` 在平板 / 桌面宽度下不再显示拖拽手柄。居中卡片不可下拉，多出来的横条只会让人误以为弹层卡住了。

## 0.3.2

### Fixed

- `showMcDialog` / `showMcConfirmDialog` / `showMcInputDialog` 移除 Flutter 3.47 中 `CupertinoPopupSurface` 自带的 13px 超椭圆裁剪与额外背景模糊，修复弹窗圆角出现双层错位的问题。弹窗现在只保留一层 24px 玻璃表面。

## 0.3.1

### Fixed

- `showMcDialog` / `showMcConfirmDialog` / `showMcInputDialog` 与 `showMcBottomSheet` 的文本不再继承 Flutter 在没有 Material/Scaffold 祖先时使用的黄色调试下划线样式；弹窗与弹层内部现在提供正常的 `DefaultTextStyle`。
- `McFeedback` toast 的标题与消息显式设置 `TextDecoration.none`。

## 0.3.0

迁移 `ios_club_app` 的 UI 能力到 `luamris_ui`。这是一次 minor 版本升级，包含视觉与 API 变更。

### Added

- **iOS 色板**：`McColors` 新增 `groupedBackground`、`cardOverlay`、`surfaceRaised`、`surfaceMuted`、`surfaceSunken`、`borderStrong`、`inverseLabel`、`indigo` / `purple` / `pink` / `cyan` / `yellow`（含 `...Soft`）、`onAccent`、`selectionFill`、`shadowColor`、`skeletonBase`、`skeletonHighlight`。
- **iOS 风格别名**：`appBackground`、`cardBackground`、`label`、`danger`。
- **语义圆角**：`McRadii.control` (8)、`navigation` (12)、`panel` (16)、`card` (18)、`tile` (22)、`sheetTop` (18)、`handle` (2.5)、`indicator` (2)，以及对应的 `Radius` / `BorderRadius` 常量。
- **平滑圆角**：新增 `McSmoothCorners`（基于 `smooth_corner`），卡片、按钮、列表行、输入框、弹出层统一使用 squircle 圆角。
- **`McCard.grouped`**：零内边距分组卡片，用于承载 `McListTile`。
- **对话框 API**：
  - `showMcDialog<T>` — 通用多操作对话框
  - `showMcConfirmDialog` — 增强确认框
  - `showMcInputDialog` — 输入框对话框（返回值 `String?`）
  - `McDialogAction<T>`
- **`McAppBar`**：Material `AppBar` 包装，支持自动返回按钮、`titleWidget` 与 `bottom`。
- **`McMenu` / `McMenuItem`**：玻璃风格弹出菜单，支持禁用项与危险操作色。
- **`context.mc.colors`**：直接访问原始 `McColors` token；兜底值现在按当前亮度解析。
- **主题参数**：`McThemeData.materialTheme` 与 `wrap` 新增 `fontFamily`、`locale`；`de` / `ru` 语言自动将文字缩小 0.92。
- **主题对齐**：补齐 `textTheme` 颜色、`textButtonTheme`、`iconTheme`、`tabBarTheme`、`dialogTheme` 标题/正文样式、`snackBarTheme` 字号 / `elevation: 0` / 平滑圆角。
- `showMcBottomSheet` 新增 `maxHeight`、`showHandle`、`contentPadding` 与 `scrollable` 参数。
- `McCard` 四个命名构造函数新增 `margin`。
- `McField.text` / `McField.password` 新增 `autofocus`。
- `McPageScaffold` 新增 `backgroundColor`。

### Changed

- **主色**：`primary` 从 `#0071E3` 改为 iOS 系统蓝 `#007AFF`（暗色 `#0A84FF`）。
- **文字 / 表面色**：`foreground` 改为纯黑/纯白；`secondaryLabel`、`secondary`、`muted`、`border`、`input` 改为 iOS 系统值。
- **列表行**：`McListTile` 扩展为完整 ClubListTile API（`onLongPress`、`contentPadding`、`borderRadius`、`enabled`、`selected`、`showChevron`、`titleTextStyle`、`subtitleTextStyle`、`selectedBackgroundColor`）。默认内边距改为水平 16 + 垂直 14/10，默认圆角 18。
- **卡片**：`McCard` 默认圆角从 24 改为 18，并使用平滑圆角与 iOS 阴影。
- **按钮 / 输入框**：`McButton` 默认圆角从 16 改为 12；`McField` 改为 12 圆角并使用 `input` 填充色。
- **页面背景**：`McPageScaffold` 与 `MaterialApp` 的 scaffold 背景改为 `groupedBackground`（浅色 `#F8F8F8`）。
- **底层弹窗**：`showMcBottomSheet` 顶部圆角从 24 改为 18，使用平滑圆角。
- **主题**：`McThemeData.materialTheme` 的 Card / BottomSheet / Input 形状与 ColorScheme 同步更新；`McThemeData.wrap` 支持显式 `colors:`，并优先从 `CupertinoTheme` 解析亮度。
- **依赖约束**：`cupertino_ui` 收紧为 `^1.1.3`，`material_ui` 收紧为 `^1.7.0`。
- **仓库地址**：`homepage` / `repository` 改为 `LumarisTeam/luamris_ui`。
- **非圆形头像**：使用平滑圆角裁剪。

### Deprecated

- `McListTile.padding` → 使用 `contentPadding`
- `McListTile.titleStyle` → 使用 `titleTextStyle`

### Breaking

- 直接调用 `McColors(...)` 构造器的代码需要补充新增的 22 个必填字段；推荐使用 `McColors.light` / `McColors.dark`、`copyWith` 或 `lerp`。
- `McListTile` 的默认内边距与 `McCard` 的默认圆角发生变化，布局可能与旧版本略有不同。

### Unchanged

- 对话框视觉保持不变：24px 圆角、玻璃模糊、20px 内边距、16px 圆角操作按钮。
- Toast 视觉保持不变。

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

import 'buttons_demo.dart';
import 'cards_demo.dart';
import 'list_tiles_demo.dart';
import 'badges_demo.dart';
import 'avatars_demo.dart';
import 'fields_demo.dart';
import 'code_field_demo.dart';
import 'empty_demo.dart';
import 'bottom_sheet_demo.dart';
import 'dialogs_demo.dart';
import 'popover_menu_demo.dart';
import 'responsive_demo.dart';
import 'sidebar_demo.dart';
import 'toolbar_demo.dart';
import 'skeleton_demo.dart';
import 'motion_demo.dart';
import 'controls_demo.dart';
import 'navigation_demo.dart';

typedef _DemoEntry = ({
  IconData icon,
  String title,
  String subtitle,
  Widget page,
});

/// Catalog of the components: a list on phones, a sidebar with a preview on
/// wide screens.
class ComponentsPage extends StatefulWidget {
  const ComponentsPage({super.key});

  @override
  State<ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<ComponentsPage> {
  static const List<({String title, List<_DemoEntry> entries})> _groups = [
    (
      title: '基础组件',
      entries: [
        (
          icon: CupertinoIcons.circle_grid_3x3_fill,
          title: '按钮 McButton',
          subtitle: '四种样式 · 尺寸 · 图标 · 加载中 · 顶栏按钮组',
          page: ButtonsDemo(),
        ),
        (
          icon: CupertinoIcons.square_on_square,
          title: '卡片 McCard',
          subtitle: 'glass · elevated · flat',
          page: CardsDemo(),
        ),
        (
          icon: CupertinoIcons.list_bullet,
          title: '列表与分组',
          subtitle: 'McSection · McListTile · McEventTile · McSwipeAction',
          page: ListTilesDemo(),
        ),
        (
          icon: CupertinoIcons.tag_fill,
          title: '标签 & 统计',
          subtitle: 'McBadge · McStatChip',
          page: BadgesDemo(),
        ),
        (
          icon: CupertinoIcons.person_crop_circle_fill,
          title: '头像 McAvatar',
          subtitle: 'network · SVG · initials fallback',
          page: AvatarsDemo(),
        ),
        (
          icon: CupertinoIcons.tray,
          title: '空状态 McEmpty',
          subtitle: 'placeholder · retry',
          page: EmptyDemo(),
        ),
        (
          icon: CupertinoIcons.rectangle_grid_1x2,
          title: '骨架屏 McSkeleton',
          subtitle: '基础形状 · 列表 · 卡片 · 加载切换',
          page: SkeletonDemo(),
        ),
        (
          icon: CupertinoIcons.sparkles,
          title: '交互动效 McMotion',
          subtitle: '弹簧按压 · 滚动数字 · 逐项入场',
          page: MotionDemo(),
        ),
      ],
    ),
    (
      title: '输入',
      entries: [
        (
          icon: CupertinoIcons.slider_horizontal_3,
          title: '选择控件',
          subtitle: '分段 · 开关 · 滑块 · 勾选 · 搜索',
          page: ControlsDemo(),
        ),
        (
          icon: CupertinoIcons.pencil,
          title: '表单 McField',
          subtitle: 'McFormSection · McFormRow · HIG 分组表单',
          page: FieldsDemo(),
        ),
        (
          icon: CupertinoIcons.lock_shield,
          title: '验证码 McCodeField',
          subtitle: '3 + 3 · 粘贴 · 验证与重试',
          page: CodeFieldDemo(),
        ),
      ],
    ),
    (
      title: '弹出与反馈',
      entries: [
        (
          icon: CupertinoIcons.rectangle_stack,
          title: '弹出层 & 反馈',
          subtitle: '底部弹层 · 堆叠模态 · 操作表 · 提示条',
          page: BottomSheetDemo(),
        ),
        (
          icon: CupertinoIcons.chevron_down_circle,
          title: '菜单',
          subtitle: 'McPopoverMenu · McContextMenu',
          page: PopoverMenuDemo(),
        ),
        (
          icon: CupertinoIcons.exclamationmark_bubble,
          title: '对话框',
          subtitle: 'Confirm · Input · Multi-action',
          page: DialogsDemo(),
        ),
      ],
    ),
    (
      title: '导航与布局',
      entries: [
        (
          icon: CupertinoIcons.device_phone_portrait,
          title: '页面与导航',
          subtitle: '大标题 · 标签页 · 转场 · 自适应导航',
          page: NavigationDemo(),
        ),
        (
          icon: CupertinoIcons.wrench,
          title: 'macOS 工具栏',
          subtitle: 'McToolBar · 下拉菜单 · 溢出操作',
          page: ToolbarDemo(),
        ),
        (
          icon: CupertinoIcons.sidebar_left,
          title: 'macOS 侧边栏',
          subtitle: 'McSidebar · 拖拽宽度 · 窗口焦点',
          page: SidebarDemo(),
        ),
        (
          icon: CupertinoIcons.square_grid_2x2,
          title: '响应式布局',
          subtitle: 'McResponsive · McTwoPane',
          page: ResponsiveDemo(),
        ),
      ],
    ),
  ];

  static final _entries = [for (final group in _groups) ...group.entries];

  static final _destinations = [
    for (final entry in _entries)
      McSidebarDestination(icon: entry.icon, label: entry.title),
  ];

  int _selectedIndex = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return McResponsive.isDesktop(context)
        ? _buildDesktop(context)
        : _buildCatalog(context);
  }

  Widget _buildDesktop(BuildContext context) {
    final m = context.mc;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 236,
          child: SafeArea(
            child: McSidebar(
              items: _destinations,
              selectedIndex: _selectedIndex,
              onItemSelected: (index) => setState(() => _selectedIndex = index),
              top: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    header: true,
                    child: Text('Luamris UI', style: m.textSection),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 1, child: ColoredBox(color: m.border)),
        Expanded(
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: _entries[_selectedIndex].page,
          ),
        ),
      ],
    );
  }

  Widget _buildCatalog(BuildContext context) {
    final m = context.mc;
    final query = _searchQuery.toLowerCase();
    final filteredGroups = [
      for (final group in _groups)
        (
          title: group.title,
          entries: [
            for (final entry in group.entries)
              if (query.isEmpty ||
                  entry.title.toLowerCase().contains(query) ||
                  entry.subtitle.toLowerCase().contains(query))
                entry,
          ],
        ),
    ].where((g) => g.entries.isNotEmpty).toList();

    return McPageScaffold(
      title: 'Luamris UI',
      maxContentWidth: 640,
      searchConfig: McPageSearchConfig(
        placeholder: '搜索组件',
        cancelText: '取消',
        onChanged: (value) => setState(() => _searchQuery = value.trim()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (filteredGroups.isEmpty)
            const McEmpty.placeholder(
              icon: CupertinoIcons.search,
              title: '未找到匹配的组件',
              description: '请尝试其他关键词',
            ),
          for (final group in filteredGroups) ...[
            McSection(
              header: Text(group.title),
              children: [
                for (final entry in group.entries)
                  McListTile(
                    leading: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: m.primarySoft,
                        borderRadius: BorderRadius.circular(m.radiusControl),
                      ),
                      child: Icon(entry.icon, color: m.primary, size: 18),
                    ),
                    title: Text(entry.title),
                    subtitle: Text(entry.subtitle),
                    showChevron: true,
                    onTap: () => Navigator.of(context)
                        .push(McPageRoute<void>(builder: (_) => entry.page)),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

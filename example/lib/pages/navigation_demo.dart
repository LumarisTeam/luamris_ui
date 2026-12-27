import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

class NavigationDemo extends StatelessWidget {
  const NavigationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = <(IconData, String, String, Widget)>[
      (
        CupertinoIcons.textformat_size,
        '大标题页面',
        'McPageScaffold · 下拉刷新 · 内嵌搜索',
        const _LargeTitlePage(),
      ),
      (
        CupertinoIcons.doc_plaintext,
        '标签页面',
        'McPageScaffold.builder · McTabBar',
        const _TabbedPage(),
      ),
      (
        CupertinoIcons.tag,
        '动态标签栏',
        'McTabBar.controlled · 标签来自服务器',
        const _DynamicTabsPage(),
      ),
      (
        CupertinoIcons.arrow_right_square,
        '页面路由 McPageRoute',
        '视差转场 · 边缘右滑返回 · 减弱动态时淡入',
        const _McPageRouteDetailDemo(),
      ),
      (
        CupertinoIcons.sidebar_right,
        '导航栏与侧边导航 McNavigationRail',
        '窄屏底部导航栏 · 宽屏侧边导航 · 角标',
        const _RailPage(),
      ),
      (
        CupertinoIcons.sidebar_left,
        '自适应导航 McAdaptiveNavigationShell',
        '窄屏底部标签栏 · 宽屏侧边栏',
        const _AdaptiveShellPreviewPage(),
      ),
    ];
    return McPageScaffold(
      title: '页面与导航',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: McSection(
        footer: const Text('示例首页底部的导航栏就是 McBottomBar。'),
        children: [
          for (final (icon, title, subtitle, page) in entries)
            McListTile(
              leading: Icon(icon, color: context.mc.primary),
              title: Text(title),
              subtitle: Text(subtitle),
              showChevron: true,
              onTap: () => Navigator.of(context)
                  .push(McPageRoute<void>(title: title, builder: (_) => page)),
            ),
        ],
      ),
    );
  }
}

class _LargeTitlePage extends StatefulWidget {
  const _LargeTitlePage();

  @override
  State<_LargeTitlePage> createState() => _LargeTitlePageState();
}

class _LargeTitlePageState extends State<_LargeTitlePage> {
  String _query = '';
  int _refreshCount = 0;

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _refreshCount++);
    McFeedback.showSuccess(context, message: '刷新完成（第 $_refreshCount 次）');
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (var i = 1; i <= 20; i++)
        if ('课程 $i'.contains(_query)) '课程 $i',
    ];
    return McPageScaffold(
      title: '全部课程',
      onRefresh: _refresh,
      searchConfig: McPageSearchConfig(
        placeholder: '搜索课程',
        cancelText: '取消',
        onChanged: (value) => setState(() => _query = value.trim()),
      ),
      child: rows.isEmpty
          ? const McEmpty.placeholder(
              icon: CupertinoIcons.search,
              title: '没有匹配的课程',
              description: '请尝试其他关键词',
            )
          : McSection(
              children: [for (final row in rows) McListTile(title: Text(row))],
            ),
    );
  }
}

class _TabbedPage extends StatelessWidget {
  const _TabbedPage();

  static const _tabs = ['大一', '大二', '大三', '大四'];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Builder(
        builder: (context) => McPageScaffold.builder(
          title: '培养方案',
          actions: [
            IconButton(
              tooltip: '刷新',
              onPressed: () => McFeedback.showInfo(context, message: '已刷新'),
              icon: const Icon(CupertinoIcons.arrow_clockwise),
            ),
          ],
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
                  padding: safePadding + const EdgeInsets.all(16),
                  children: [
                    McSection(
                      children: [
                        for (var i = 1; i <= 14; i++)
                          McListTile(
                            title: Text('$tab课程 $i'),
                            trailing: const Text('3 学分'),
                          ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DynamicTabsPage extends StatefulWidget {
  const _DynamicTabsPage();

  @override
  State<_DynamicTabsPage> createState() => _DynamicTabsPageState();
}

class _DynamicTabsPageState extends State<_DynamicTabsPage> {
  static const _fixed = ['最新', '热榜'];
  static const _tags = ['二手书', '数码', '自行车', '宿舍好物', '求购', '失物招领'];

  List<String> _labels = _fixed;
  String _selected = _fixed.first;
  bool _loading = false;

  Future<void> _loadTags() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _labels = [..._fixed, ..._tags];
    });
  }

  void _removeTags() => setState(() {
    _labels = _fixed;
    if (!_fixed.contains(_selected)) _selected = _fixed.first;
  });

  @override
  Widget build(BuildContext context) {
    final hasTags = _labels.length > _fixed.length;
    return McPageScaffold.builder(
      title: '动态标签栏',
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(kTextTabBarHeight),
        child: McTabBar.controlled(
          labels: _labels,
          selectedIndex: _labels.indexOf(_selected),
          onSelected: (index) => setState(() => _selected = _labels[index]),
          trailing: _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: CupertinoActivityIndicator(radius: 8),
                )
              : null,
        ),
      ),
      bodyBuilder: (context, safePadding) => ListView(
        padding: safePadding + const EdgeInsets.all(16),
        children: [
          McSection(
            footer: const Text('选中项由页面保存，不需要 TabController。'),
            children: [
              McListTile(title: const Text('当前标签'), trailing: Text(_selected)),
              McListTile(
                title: Text(hasTags ? '移除标签' : '加载标签'),
                onTap: _loading ? null : (hasTags ? _removeTags : _loadTags),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RailPage extends StatefulWidget {
  const _RailPage();

  @override
  State<_RailPage> createState() => _RailPageState();
}

class _RailPageState extends State<_RailPage> {
  int _index = 0;
  int _unread = 3;
  bool? _showRail;

  @override
  Widget build(BuildContext context) {
    final showRail = _showRail ?? !McResponsive.isPhone(context);
    final items = [
      const McBottomBarItem(
        icon: Icon(CupertinoIcons.house),
        selectedIcon: Icon(CupertinoIcons.house_fill),
        label: '首页',
      ),
      const McBottomBarItem(
        icon: Icon(CupertinoIcons.book),
        selectedIcon: Icon(CupertinoIcons.book_fill),
        label: '评价',
        badge: '',
        badgeSemanticLabel: '有更新',
      ),
      McBottomBarItem(
        icon: const Icon(CupertinoIcons.bell),
        selectedIcon: const Icon(CupertinoIcons.bell_fill),
        label: '通知',
        badge: _unread == 0 ? null : (_unread > 99 ? '99+' : '$_unread'),
        badgeSemanticLabel: '$_unread 条未读',
      ),
      const McBottomBarItem(
        icon: Icon(CupertinoIcons.person),
        selectedIcon: Icon(CupertinoIcons.person_fill),
        label: '我的',
      ),
    ];
    void select(int index) => setState(() => _index = index);

    final page = McPageScaffold(
      title: items[_index].label,
      navigationBarStyle: McNavigationBarStyle.compact,
      child: McSection(
        children: [
          McListTile(
            title: const Text('使用侧边导航'),
            trailing: McSwitch(
              value: showRail,
              onChanged: (value) => setState(() => _showRail = value),
            ),
          ),
          McListTile(
            title: const Text('增加未读'),
            trailing: Text('$_unread'),
            onTap: () => setState(() => _unread += 48),
          ),
          McListTile(
            title: const Text('全部已读'),
            onTap: () => setState(() => _unread = 0),
          ),
        ],
      ),
    );

    return Scaffold(
      extendBody: true,
      body: showRail
          ? Row(
              children: [
                McNavigationRail(
                  items: items,
                  selectedIndex: _index,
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
          : page,
      bottomNavigationBar: showRail
          ? null
          : McBottomBar(
              items: items,
              selectedIndex: _index,
              onItemSelected: select,
            ),
    );
  }
}

class _McPageRouteDetailDemo extends StatelessWidget {
  const _McPageRouteDetailDemo();

  @override
  Widget build(BuildContext context) {
    return McPageScaffold(
      title: '二级详情',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: McCard.elevated(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('边缘右滑返回测试', style: McTextStyles.navTitle(context)),
            const SizedBox(height: McSpacing.xs),
            Text(
              '从屏幕左边缘 20pt 区域向右拖动即可 1:1 跟手返回上一页；若系统开启了「减弱动态效果」，McPageRoute 会自动降级为平滑淡入淡出。',
              style: McTextStyles.subhead(context)
                  .copyWith(color: context.mc.secondaryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdaptiveShellPreviewPage extends StatefulWidget {
  const _AdaptiveShellPreviewPage();

  @override
  State<_AdaptiveShellPreviewPage> createState() =>
      _AdaptiveShellPreviewPageState();
}

class _AdaptiveShellPreviewPageState extends State<_AdaptiveShellPreviewPage> {
  int _index = 0;
  final _sidebarController = McSidebarController();

  @override
  void dispose() {
    _sidebarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = const [
      McSidebarDestination(
        icon: CupertinoIcons.house,
        selectedIcon: CupertinoIcons.house_fill,
        label: '主页',
      ),
      McSidebarDestination(
        icon: CupertinoIcons.calendar,
        selectedIcon: CupertinoIcons.calendar_today,
        label: '课表',
      ),
      McSidebarDestination(
        icon: CupertinoIcons.gear,
        selectedIcon: CupertinoIcons.gear_solid,
        label: '设置',
      ),
    ];

    final pages = [
      for (final d in destinations)
        McPageScaffold(
          title: d.label,
          navigationBarStyle: McNavigationBarStyle.compact,
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('退出预览'),
          ),
          trailing: McResponsive.isPhone(context)
              ? null
              : CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _sidebarController.toggle,
                  child: const Icon(CupertinoIcons.sidebar_left, size: 20),
                ),
          child: McCard.elevated(
            child: Text(
              '当前处于「${d.label}」标签。\n调整窗口宽度越过 768pt 即可观察底部 50pt TabBar 与左侧弹簧侧边栏的自动切换。',
              style: McTextStyles.callout(context),
            ),
          ),
        ),
    ];

    return McAdaptiveNavigationShell(
      destinations: destinations,
      selectedIndex: _index,
      onDestinationSelected: (i) => setState(() => _index = i),
      sidebarController: _sidebarController,
      pages: pages,
    );
  }
}

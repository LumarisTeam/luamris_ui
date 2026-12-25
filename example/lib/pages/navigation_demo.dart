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
        CupertinoIcons.arrow_right_square,
        '页面路由 McPageRoute',
        '视差转场 · 边缘右滑返回 · 减弱动态时淡入',
        const _McPageRouteDetailDemo(),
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
        footer: const Text('示例底部的导航栏就是 McBottomBar。'),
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

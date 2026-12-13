import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class CupertinoHigDemo extends StatefulWidget {
  const CupertinoHigDemo({super.key});

  @override
  State<CupertinoHigDemo> createState() => _CupertinoHigDemoState();
}

class _CupertinoHigDemoState extends State<CupertinoHigDemo> {
  int _segment = 0;
  String _query = '';
  int _refreshCount = 0;

  static const _segmentLabels = ['日视图', '周视图', '月视图'];
  static const _segmentDescs = [
    'iOS 临界阻尼弹簧 (k=503.55, c=44.88, ~412ms)',
    '支持点击切换与拖拽滑动，自带选定触觉反馈',
    '外圆角 9pt · 滑块圆角 7pt · 最小高度 28pt',
  ];

  Future<void> _handleRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _refreshCount++);
    McFeedback.showSuccess(context, message: '刷新完成（第 $_refreshCount 次）');
  }

  void _openStackedSheet(BuildContext context, {int level = 1}) {
    showMcSheet<void>(
      context: context,
      builder: (sheetContext) => McPageScaffold(
        title: '堆叠模态页 #$level',
        navigationBarStyle: McNavigationBarStyle.compact,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('关闭'),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            McCard.elevated(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'showMcSheet 卡片景深堆叠',
                    style: McTextStyles.navTitle(sheetContext),
                  ),
                  const SizedBox(height: McSpacing.xs),
                  Text(
                    '手机端采用原生 CupertinoSheetRoute：底层页面缩小至 0.9165× 并过渡为 12pt 圆角，顶部留白 8%，支持下拉关闭与多层堆叠；平板/桌面端自动切换为居中玻璃模态窗。',
                    style: McTextStyles.subhead(sheetContext)
                        .copyWith(color: sheetContext.mc.secondaryLabel),
                  ),
                  const SizedBox(height: McSpacing.md),
                  Wrap(
                    spacing: McSpacing.xs,
                    runSpacing: McSpacing.xs,
                    children: [
                      McButton.primary(
                        size: McButtonSize.medium,
                        onPressed: () =>
                            _openStackedSheet(sheetContext, level: level + 1),
                        child: Text('再叠加一层 (#${level + 1})'),
                      ),
                      McButton.secondary(
                        size: McButtonSize.medium,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('返回上一层'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final items = const [
      ('大标题 Large Title', '34pt · Bold · +0.38'),
      ('导航标题 Nav Title', '17pt · SemiBold · -0.41'),
      ('正文 Callout', '16pt · Regular · -0.32'),
      ('副标题 Subhead', '15pt · Regular · -0.23'),
      ('脚注 Footnote', '13pt · Regular · -0.08'),
      ('标签 Tab Label', '10pt · Medium · -0.24'),
    ];
    final filtered = _query.isEmpty
        ? items
        : items
              .where(
                (e) =>
                    e.$1.toLowerCase().contains(_query.toLowerCase()) ||
                    e.$2.toLowerCase().contains(_query.toLowerCase()),
              )
              .toList();

    return McPageScaffold(
      title: 'Cupertino HIG',
      onRefresh: _handleRefresh,
      searchConfig: McPageSearchConfig(
        placeholder: '筛选下方光学字号规范…',
        cancelText: '取消',
        onChanged: (v) => setState(() => _query = v.trim()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本页启用了大标题滚动毛玻璃、下拉刷新（100pt 触发）与 36pt 内嵌搜索栏。',
            style: McTextStyles.footnote(context),
          ),
          const SizedBox(height: McSpacing.lg),

          // 1. Segmented Control
          Text('滑动分段控制器 McSegmentedControl', style: m.textSection),
          const SizedBox(height: McSpacing.xs),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                McSegmentedControl<int>(
                  groupValue: _segment,
                  onValueChanged: (value) {
                    if (value != null) setState(() => _segment = value);
                  },
                  children: {
                    for (var i = 0; i < _segmentLabels.length; i++)
                      i: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(_segmentLabels[i]),
                      ),
                  },
                ),
                const SizedBox(height: McSpacing.sm),
                Text(
                  _segmentDescs[_segment],
                  style: McTextStyles.footnote(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: McSpacing.xl),

          // 2. Stacked Sheet & Page Route & Adaptive Shell
          Text('页面转场、堆叠模态与自适应导航', style: m.textSection),
          const SizedBox(height: McSpacing.xs),
          McCard.groupedList(
            children: [
              McListTile(
                leading: Icon(
                  CupertinoIcons.rectangle_stack_fill,
                  color: m.primary,
                  size: 22,
                ),
                title: const Text('卡片堆叠模态 showMcSheet'),
                subtitle: const Text('手机端底层 0.9165× 缩放堆叠 · 桌面端居中玻璃窗'),
                showChevron: true,
                onTap: () => _openStackedSheet(context),
              ),
              McListTile(
                leading: Icon(
                  CupertinoIcons.arrow_right_square_fill,
                  color: m.primary,
                  size: 22,
                ),
                title: const Text('页面路由 McPageRoute'),
                subtitle: const Text('500ms 视差转场 · 20pt 边缘右滑 · 减弱动态降级'),
                showChevron: true,
                onTap: () => Navigator.of(context).push(
                  McPageRoute<void>(
                    title: '二级详情',
                    builder: (_) => const _McPageRouteDetailDemo(),
                  ),
                ),
              ),
              McListTile(
                leading: Icon(
                  CupertinoIcons.sidebar_left,
                  color: m.primary,
                  size: 22,
                ),
                title: const Text('自适应导航壳 McAdaptiveNavigationShell'),
                subtitle: const Text('< 768pt 底部毛玻璃 TabBar · ≥ 768pt 弹簧侧边栏'),
                showChevron: true,
                onTap: () => Navigator.of(context).push(
                  McPageRoute<void>(
                    builder: (_) => const _AdaptiveShellPreviewPage(),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: McSpacing.xl),

          // 3. Context Menu
          Text('长按上下文菜单 McContextMenu', style: m.textSection),
          const SizedBox(height: McSpacing.xs),
          McContextMenu(
            actions: [
              McContextMenuAction(
                label: '复制内容',
                icon: CupertinoIcons.doc_on_doc,
                onPressed: () =>
                    McFeedback.showInfo(context, message: '已复制示例内容'),
              ),
              McContextMenuAction(
                label: '收藏',
                icon: CupertinoIcons.star,
                onPressed: () =>
                    McFeedback.showSuccess(context, message: '已加入收藏'),
              ),
              McContextMenuAction(
                label: '删除',
                icon: CupertinoIcons.trash,
                isDestructive: true,
                onPressed: () =>
                    McFeedback.showError(context, message: '触发了危险操作'),
              ),
            ],
            child: McCard.elevated(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: m.primarySoft,
                      borderRadius: BorderRadius.circular(McRadii.navigation),
                    ),
                    child: Icon(
                      CupertinoIcons.hand_draw,
                      color: m.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: McSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '长按（移动端）或右键（桌面端）此卡片',
                          style: McTextStyles.navTitle(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '蓄力缩放 1.02× → 1.15×，弹出 250pt 毛玻璃菜单',
                          style: McTextStyles.footnote(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: McSpacing.xl),

          // 4. Typography & Spacing tokens
          Text('HIG 光学字号与 8pt 间距令牌', style: m.textSection),
          const SizedBox(height: McSpacing.xs),
          McCard.groupedList(
            children: [
              if (filtered.isEmpty)
                const McListTile(
                  title: Text('无匹配字号'),
                  subtitle: Text('请清空上方搜索框查看全部'),
                )
              else
                for (final (label, spec) in filtered)
                  McListTile(title: Text(label), subtitle: Text(spec)),
            ],
          ),
        ],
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

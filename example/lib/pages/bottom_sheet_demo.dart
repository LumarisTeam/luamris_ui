import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class BottomSheetDemo extends StatefulWidget {
  const BottomSheetDemo({super.key});

  @override
  State<BottomSheetDemo> createState() => _BottomSheetDemoState();
}

class _BottomSheetDemoState extends State<BottomSheetDemo> {
  String _appearance = '跟随系统';

  @override
  Widget build(BuildContext context) {
    return McPageScaffold(
      title: '弹出层 & 反馈',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const McSectionHeader(title: Text('BottomSheet 底部弹出层')),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              McButton.primary(
                onPressed: () => _showBottomSheet(context),
                child: const Text('打开底部弹出层'),
              ),
              McButton.secondary(
                onPressed: () => _showDetentSheet(context),
                child: const Text('打开三档弹层'),
              ),
              McButton.secondary(
                onPressed: () => _openStackedSheet(context),
                child: const Text('打开卡片堆叠 Sheet'),
              ),
              McButton.secondary(
                onPressed: () => _showActionSheet(context),
                child: const Text('打开操作表'),
              ),
              McButton.secondary(
                onPressed: () => _showPostActions(context),
                child: const Text('打开帖子操作'),
              ),
            ],
          ),

          const SizedBox(height: 28),
          const McSectionHeader(title: Text('Toast 消息提示')),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              McButton.secondary(
                onPressed: () =>
                    McFeedback.showInfo(context, message: '这是一条信息提示'),
                child: const Text('Info'),
              ),
              McButton.secondary(
                onPressed: () =>
                    McFeedback.showSuccess(context, message: '操作成功！'),
                child: const Text('Success'),
              ),
              McButton.secondary(
                onPressed: () =>
                    McFeedback.showError(context, message: '操作失败，请重试'),
                child: const Text('Error'),
              ),
            ],
          ),

          const SizedBox(height: 28),
          const McSectionHeader(title: Text('Confirm 确认对话框')),
          McButton.danger(
            onPressed: () => _showConfirm(context),
            child: const Text('删除确认'),
          ),
        ],
      ),
    );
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

  Future<void> _showPostActions(BuildContext context) async {
    final action = await showMcActionSheet(
      context: context,
      title: '帖子',
      message: '选择要执行的操作',
      cancelText: '取消',
      options: const [
        McActionSheetOption(
          value: '已分享',
          label: '分享',
          icon: CupertinoIcons.share,
        ),
        McActionSheetOption(
          value: '已删除',
          label: '删除',
          icon: CupertinoIcons.trash,
          isDestructive: true,
        ),
      ],
    );
    if (action != null && context.mounted) {
      McFeedback.showSuccess(context, message: action);
    }
  }

  Future<void> _showActionSheet(BuildContext context) async {
    final selected = await showMcActionSheet(
      context: context,
      title: '外观',
      message: '选择应用的显示模式',
      cancelText: '取消',
      selectedValue: _appearance,
      options: [
        for (final label in const ['跟随系统', '浅色', '深色'])
          McActionSheetOption(value: label, label: label),
      ],
    );
    if (selected != null && mounted) setState(() => _appearance = selected);
  }

  void _showDetentSheet(BuildContext context) {
    showMcBottomSheet(
      context: context,
      detents: const [0.35, 0.60, 0.85],
      scrollable: true,
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('附近地点', style: ctx.mc.textSection),
          const SizedBox(height: 8),
          const Text('拖动顶部手柄，在三档高度间切换。'),
          const SizedBox(height: 16),
          McSection(
            children: [
              for (final name in const [
                '图书馆',
                '教学楼',
                '体育馆',
                '学生中心',
                '食堂',
                '校医院',
                '校园书店',
                '行政楼',
              ])
                McListTile(
                  leading: const Icon(CupertinoIcons.location),
                  title: Text(name),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showBottomSheet(BuildContext context) {
    showMcBottomSheet(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      builder: (ctx) {
        final m = ctx.mc;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('分享到', style: m.textSection),
            const SizedBox(height: 16),
            McSection(
              children: [
                McListTile(
                  leading: Icon(CupertinoIcons.paperplane, color: m.primary),
                  title: const Text('发送给好友'),
                  onTap: () => Navigator.of(ctx).pop(),
                ),
                McListTile(
                  leading: Icon(CupertinoIcons.link, color: m.primary),
                  title: const Text('复制链接'),
                  onTap: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            McButton.secondary(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showConfirm(BuildContext context) async {
    final result = await McFeedback.confirm(
      context,
      title: '确认删除',
      message: '此操作无法撤销，确定要删除该项吗？',
      confirmText: '删除',
      cancelText: '取消',
      destructive: true,
    );
    if (result == true && context.mounted) {
      McFeedback.showSuccess(context, message: '已删除');
    }
  }
}

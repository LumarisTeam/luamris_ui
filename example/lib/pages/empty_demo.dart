import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class EmptyDemo extends StatelessWidget {
  const EmptyDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return McPageScaffold(
      title: '空状态 McEmpty',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const McSectionHeader(title: Text('Placeholder 占位空状态')),
          McEmpty.placeholder(
            icon: CupertinoIcons.tray,
            title: '暂无数据',
            description: '这里还没有任何内容，稍后再来看看吧。',
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('Retry 错误重试')),
          McEmpty.retry(
            title: '加载失败',
            description: '请检查网络连接后重试。',
            onRetry: () async {
              await Future<void>.delayed(const Duration(seconds: 1));
              if (context.mounted) {
                McFeedback.showSuccess(context, message: '加载成功！');
              }
            },
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('自定义操作按钮')),
          McEmpty.placeholder(
            icon: CupertinoIcons.calendar_badge_plus,
            title: '还没有课表',
            description: '点击下方按钮创建你的第一份课表。',
            action: McButton.primary(
              onPressed: () {
                McFeedback.showInfo(context, message: '跳转到创建页面...');
              },
              child: const Text('创建课表'),
            ),
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('无卡片、无说明')),
          const McCard.flat(
            child: McEmpty.placeholder(
              icon: CupertinoIcons.search,
              title: '没有搜索结果',
              card: false,
            ),
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('Loading 加载状态 McLoading')),
          const McCard.flat(
            child: Center(
              child: McLoading(title: '正在加载', message: '首次加载需要几秒钟'),
            ),
          ),
          const SizedBox(height: 12),
          const McCard.flat(child: McLoading(title: '正在同步', compact: true)),
          const SizedBox(height: 12),
          McButton.secondary(
            onPressed: () => Navigator.of(context).push(
              McPageRoute<void>(builder: (_) => const _CenteredLoadingPage()),
            ),
            child: const Text('整页居中 McSliverCenter'),
          ),
        ],
      ),
    );
  }
}

class _CenteredLoadingPage extends StatelessWidget {
  const _CenteredLoadingPage();

  @override
  Widget build(BuildContext context) => const McPageScaffold(
    title: '消息',
    slivers: [McSliverCenter(child: McLoading(title: '正在加载'))],
  );
}

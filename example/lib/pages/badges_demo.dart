import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class BadgesDemo extends StatefulWidget {
  const BadgesDemo({super.key});

  @override
  State<BadgesDemo> createState() => _BadgesDemoState();
}

class _BadgesDemoState extends State<BadgesDemo> {
  int _statusIndex = 0;
  int _likes = 1234;
  int _comments = 567;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;

    return McPageScaffold(
      title: '标签 & 统计',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('McBadge 徽章标签', m),
          const SizedBox(height: 10),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('语义色彩', style: m.textMuted),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    McBadge.neutral(child: Text('默认')),
                    McBadge.success(child: Text('已完成')),
                    McBadge.warning(child: Text('待处理')),
                    McBadge.error(child: Text('已取消')),
                  ],
                ),
                const SizedBox(height: 20),
                Text('状态切换（M 130 ms 色彩过渡）', style: m.textMuted),
                const SizedBox(height: 12),
                Row(
                  children: [
                    switch (_statusIndex) {
                      1 => const McBadge.success(child: Text('已完成')),
                      2 => const McBadge.warning(child: Text('待处理')),
                      3 => const McBadge.error(child: Text('已取消')),
                      _ => const McBadge.neutral(child: Text('默认')),
                    },
                    const SizedBox(width: 12),
                    McButton.secondary(
                      onPressed: () =>
                          setState(() => _statusIndex = (_statusIndex + 1) % 4),
                      child: const Text('切换状态'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('自定义颜色', style: m.textMuted),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    McBadge(
                      backgroundColor: m.primarySoft,
                      foregroundColor: m.primary,
                      child: const Text('新课推荐'),
                    ),
                    McBadge(
                      backgroundColor: m.hot.withValues(alpha: 0.12),
                      foregroundColor: m.hot,
                      child: const Text('热门'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          _sectionTitle('McStatChip 统计芯片（数字滚动）', m),
          const SizedBox(height: 10),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('点击按钮观察 McRollingText 仅滚动变化的数字位', style: m.textMuted),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    McStatChip(
                      icon: CupertinoIcons.heart_fill,
                      label: '$_likes',
                      iconColor: m.hot,
                    ),
                    McStatChip(
                      icon: CupertinoIcons.chat_bubble_fill,
                      label: '$_comments',
                    ),
                    const McStatChip(
                      icon: CupertinoIcons.eye_fill,
                      label: '8.9k',
                    ),
                    const McStatChip(icon: CupertinoIcons.share, label: '46'),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    McButton.secondary(
                      onPressed: () => setState(() => _likes--),
                      child: const Text('点赞 -1'),
                    ),
                    McButton.primary(
                      onPressed: () => setState(() => _likes++),
                      child: const Text('点赞 +1'),
                    ),
                    McButton.secondary(
                      onPressed: () => setState(() => _comments += 10),
                      child: const Text('评论 +10'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('自定义颜色', style: m.textMuted),
                const SizedBox(height: 12),
                McStatChip(
                  icon: CupertinoIcons.flame_fill,
                  label: 'Hot',
                  iconColor: m.hot,
                  backgroundColor: m.hot.withValues(alpha: 0.1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _sectionTitle(String text, McTheme m) {
  return Text(text, style: m.textSection);
}

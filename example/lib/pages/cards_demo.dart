import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class CardsDemo extends StatelessWidget {
  const CardsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.mc;

    return McPageScaffold(
      title: '卡片 McCard',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const McSectionHeader(title: Text('Glass 玻璃卡片')),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(m.radiusCard),
              gradient: LinearGradient(colors: [m.indigo, m.pink, m.warning]),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: McCard.glass(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('玻璃效果', style: m.textSection),
                    const SizedBox(height: 4),
                    Text('适合覆盖在图片或有色背景上，外观跟随「样式」页的液态玻璃开关。', style: m.textMuted),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
          const McSectionHeader(title: Text('Elevated 带阴影卡片')),
          McCard.elevated(
            onPressed: () => _showTapFeedback(context, '点击了 Elevated 卡片'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('可点击卡片', style: m.textSection),
                const SizedBox(height: 4),
                Text('带有边框和阴影，设置 onPressed 即可响应点击。', style: m.textMuted),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const McSectionHeader(title: Text('Flat 扁平卡片')),
          McCard.flat(
            onPressed: () => _showTapFeedback(context, '点击了 Flat 卡片'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('扁平卡片', style: m.textSection),
                const SizedBox(height: 4),
                Text('仅有边框无阴影，同样支持 onPressed 点击。', style: m.textMuted),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const McSectionHeader(title: Text('Grouped 分组卡片')),
          McCard.groupedList(
            children: [
              McListTile(
                leading: _groupIcon(CupertinoIcons.square_stack_3d_up, m),
                title: const Text('分组行一'),
                subtitle: const Text('图标 · 标题 · 描述'),
                showChevron: true,
                onTap: () => _showTapFeedback(context, '点击了分组行一'),
              ),
              McListTile(
                leading: _groupIcon(CupertinoIcons.list_bullet, m),
                title: const Text('分组行二'),
                subtitle: const Text('分隔线与文字对齐'),
                showChevron: true,
                onTap: () => _showTapFeedback(context, '点击了分组行二'),
              ),
            ],
          ),

          const SizedBox(height: 20),
          const McSectionHeader(title: Text('Tile 大图块（22 圆角）')),
          McCard.elevated(
            radius: McRadii.tile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('仪表盘图块', style: m.textSection),
                const SizedBox(height: 4),
                Text('使用 McRadii.tile 的 22px 平滑圆角。', style: m.textMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showTapFeedback(BuildContext context, String message) {
    McFeedback.showInfo(context, message: message);
  }
}

Widget _groupIcon(IconData icon, McTheme m) {
  return Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: m.primarySoft,
      borderRadius: BorderRadius.circular(m.radiusControl),
    ),
    child: Icon(icon, color: m.primary, size: 18),
  );
}

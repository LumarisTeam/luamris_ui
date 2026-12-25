import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart';

class ButtonsDemo extends StatelessWidget {
  const ButtonsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return McPageScaffold(
      title: '按钮 McButton',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const McSectionHeader(title: Text('Primary 主按钮')),
            McButton.primary(onPressed: () {}, child: const Text('确认提交')),
            const SizedBox(height: 8),
            McButton.primary(onPressed: null, child: const Text('禁用状态')),

            const SizedBox(height: 24),
            const McSectionHeader(title: Text('Secondary 次要按钮')),
            McButton.secondary(onPressed: () {}, child: const Text('取消')),
            const SizedBox(height: 8),
            McButton.secondary(onPressed: null, child: const Text('禁用状态')),

            const SizedBox(height: 24),
            const McSectionHeader(title: Text('Ghost 透明按钮')),
            McButton.ghost(onPressed: () {}, child: const Text('了解更多')),
            const SizedBox(height: 8),
            McButton.ghost(onPressed: null, child: const Text('禁用状态')),

            const SizedBox(height: 24),
            const McSectionHeader(title: Text('Danger 危险按钮')),
            McButton.danger(onPressed: () {}, child: const Text('删除账户')),
            const SizedBox(height: 8),
            McButton.danger(onPressed: null, child: const Text('禁用状态')),

            const SizedBox(height: 24),
            const McSectionHeader(title: Text('HIG 尺寸档位 McButtonSize')),
            Wrap(
              spacing: McSpacing.xs,
              runSpacing: McSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                McButton.primary(
                  size: McButtonSize.small,
                  onPressed: () {},
                  child: const Text('Small 28pt'),
                ),
                McButton.primary(
                  size: McButtonSize.medium,
                  onPressed: () {},
                  child: const Text('Medium 32pt'),
                ),
                McButton.primary(
                  size: McButtonSize.large,
                  onPressed: () {},
                  child: const Text('Large 44pt'),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const McSectionHeader(title: Text('图标与加载中')),
            Wrap(
              spacing: McSpacing.xs,
              runSpacing: McSpacing.xs,
              children: [
                McButton.primary(
                  icon: const Icon(CupertinoIcons.share),
                  onPressed: () {},
                  child: const Text('分享'),
                ),
                McButton.secondary(
                  loading: true,
                  onPressed: () {},
                  child: const Text('正在保存'),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const McSectionHeader(title: Text('顶栏按钮组 McGlassActionGroup')),
            Material(
              type: MaterialType.transparency,
              child: McGlassActionGroup(
                children: [
                  IconButton(
                    tooltip: '刷新',
                    onPressed: () {},
                    icon: const Icon(CupertinoIcons.arrow_clockwise),
                  ),
                  IconButton(
                    tooltip: '设置',
                    onPressed: () {},
                    icon: const Icon(CupertinoIcons.gear),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

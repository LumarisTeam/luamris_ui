import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class ListTilesDemo extends StatelessWidget {
  const ListTilesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.mc;

    return McPageScaffold(
      title: '列表 McListTile',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          McSection(
            header: const Text('左右滑动 McSwipeAction'),
            footer: const Text('支持仅展开、双向一滑到底触发（回拉可取消）以及 showLabel: false 仅图标样式。'),
            children: [
              McSwipeAction(
                borderRadius: BorderRadius.zero,
                leftActions: [
                  McSwipeActionItem(
                    label: '已读',
                    icon: CupertinoIcons.check_mark,
                    backgroundColor: m.success,
                    onPressed: () => _showToast(context, '已标记为已读'),
                  ),
                ],
                rightActions: [
                  McSwipeActionItem(
                    label: '收藏',
                    icon: CupertinoIcons.star,
                    onPressed: () => _showToast(context, '已收藏'),
                  ),
                  McSwipeActionItem(
                    label: '删除',
                    icon: CupertinoIcons.trash,
                    isDestructive: true,
                    onPressed: () => _showToast(context, '点击了删除操作'),
                  ),
                ],
                child: McListTile(
                  leading: const McAvatar(name: '通知', size: 40),
                  title: const Text('校园活动提醒（基础展开）'),
                  subtitle: const Text('默认仅展开操作按钮，点击后触发'),
                  onTap: () => _showToast(context, '打开通知'),
                ),
              ),
              McSwipeAction(
                borderRadius: BorderRadius.zero,
                allowLeftFullSwipe: true,
                allowRightFullSwipe: true,
                leftActions: [
                  McSwipeActionItem(
                    label: '已读',
                    icon: CupertinoIcons.check_mark,
                    backgroundColor: m.success,
                    onPressed: () => _showToast(context, '右滑到底：已标记为已读'),
                  ),
                  McSwipeActionItem(
                    label: '置顶',
                    icon: CupertinoIcons.pin,
                    backgroundColor: m.warning,
                    onPressed: () => _showToast(context, '已置顶'),
                  ),
                ],
                rightActions: [
                  McSwipeActionItem(
                    label: '收藏',
                    icon: CupertinoIcons.star,
                    onPressed: () => _showToast(context, '已收藏'),
                  ),
                  McSwipeActionItem(
                    label: '删除',
                    icon: CupertinoIcons.trash,
                    isDestructive: true,
                    onPressed: () => _showToast(context, '左滑到底：已删除'),
                  ),
                ],
                child: McListTile(
                  leading: const McAvatar(name: '快滑', size: 40),
                  title: const Text('双向一滑到底（Full Swipe）'),
                  subtitle: const Text('右滑到底标为已读，左滑到底直接删除'),
                  onTap: () => _showToast(context, '打开双向全滑示例'),
                ),
              ),
              McSwipeAction(
                borderRadius: BorderRadius.zero,
                actionWidth: 64,
                allowLeftFullSwipe: true,
                allowRightFullSwipe: true,
                leftActions: [
                  McSwipeActionItem(
                    label: '已读',
                    icon: CupertinoIcons.check_mark,
                    showLabel: false,
                    backgroundColor: m.success,
                    onPressed: () => _showToast(context, '仅图标：已标记为已读'),
                  ),
                ],
                rightActions: [
                  McSwipeActionItem(
                    label: '收藏',
                    icon: CupertinoIcons.star,
                    showLabel: false,
                    onPressed: () => _showToast(context, '仅图标：已收藏'),
                  ),
                  McSwipeActionItem(
                    label: '删除',
                    icon: CupertinoIcons.trash,
                    showLabel: false,
                    isDestructive: true,
                    onPressed: () => _showToast(context, '仅图标：已删除'),
                  ),
                ],
                child: McListTile(
                  leading: const McAvatar(name: '图标', size: 40),
                  title: const Text('仅图标不显示文字（showLabel: false）'),
                  subtitle: const Text('隐藏文字标签保留无障碍语义，并支持双向一滑到底'),
                  onTap: () => _showToast(context, '打开仅图标示例'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const McSectionHeader(title: Text('完整配置')),
          McSection(
            children: [
              McListTile(
                leading: const McAvatar(name: '张三', size: 40),
                title: const Text('张三'),
                subtitle: const Text('计算机科学与技术 · 2023 级'),
                showChevron: true,
                onTap: () => _showToast(context, '点击了张三'),
              ),
              McListTile(
                leading: const McAvatar(name: '李四', size: 40),
                title: const Text('李四'),
                subtitle: const Text('软件工程 · 2024 级'),
                showChevron: true,
                onTap: () => _showToast(context, '点击了李四'),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('选中与禁用')),
          McSection(
            children: [
              McListTile(
                title: const Text('当前选中项'),
                subtitle: const Text('使用 selectionFill 作为背景'),
                selected: true,
                showChevron: true,
                onTap: () => _showToast(context, '点击了选中项'),
              ),
              McListTile(
                title: const Text('禁用项'),
                subtitle: const Text('enabled: false 时不可交互'),
                enabled: false,
                showChevron: true,
                onTap: () => _showToast(context, '不应出现'),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('长按与自定义样式')),
          McCard.grouped(
            child: McListTile(
              title: const Text('长按这一行'),
              subtitle: const Text('支持 onLongPress'),
              titleTextStyle: TextStyle(
                color: m.primary,
                fontWeight: FontWeight.w700,
              ),
              onTap: () => _showToast(context, '短按'),
              onLongPress: () => _showToast(context, '长按触发'),
            ),
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('事件列表项 McEventTile（课表 / 考试统一样式）')),
          McCard.groupedList(
            children: [
              McEventTile(
                accentColor: m.primary,
                title: '数据结构与算法',
                metaRows: const [
                  [
                    McEventMeta(
                      icon: CupertinoIcons.clock,
                      label: '第 1-2 节 08:00-09:40',
                    ),
                  ],
                  [
                    McEventMeta(
                      icon: CupertinoIcons.placemark_fill,
                      label: '草堂校区 教A-204',
                    ),
                  ],
                ],
                onTap: () => _showToast(context, '点击了课程'),
              ),
              McEventTile(
                accentColor: m.warning,
                title: '高等数学（期末考试）',
                metaRows: const [
                  [
                    McEventMeta(
                      icon: CupertinoIcons.clock,
                      label: '2026-01-12 09:00-11:00',
                    ),
                  ],
                  [
                    McEventMeta(
                      icon: CupertinoIcons.placemark,
                      label: '雁塔校区 主楼 302',
                    ),
                    McEventMeta(icon: CupertinoIcons.calendar, label: '座位 18'),
                  ],
                ],
                onTap: () => _showToast(context, '点击了考试'),
              ),
            ],
          ),

          const SizedBox(height: 24),
          McSection(
            header: const Text('分组 McSection'),
            trailing: McSectionAction(
              icon: CupertinoIcons.arrow_2_circlepath,
              label: '刷新',
              onPressed: () => _showToast(context, '刷新'),
            ),
            footer: const Text('分隔线从上一行的文字开始，图标大小不影响对齐。'),
            children: [
              McListTile(
                leading: Icon(CupertinoIcons.bell, color: m.warning, size: 20),
                title: const Text('通知'),
                showChevron: true,
                onTap: () => _showToast(context, '通知设置'),
              ),
              McListTile(
                leading: Icon(
                  CupertinoIcons.lock,
                  color: m.secondaryLabel,
                  size: 20,
                ),
                title: const Text('隐私'),
                showChevron: true,
                onTap: () => _showToast(context, '隐私设置'),
              ),
              McListTile(
                leading: Icon(
                  CupertinoIcons.info_circle,
                  color: m.secondaryLabel,
                  size: 20,
                ),
                title: const Text('关于'),
                subtitle: const Text('版本 0.6.0'),
                showChevron: true,
                onTap: () => _showToast(context, '关于页面'),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('带统计芯片')),
          McSection(
            children: [
              McListTile(
                title: const Text('校园集市热门贴'),
                subtitle: const Text('二手教材转让 · 9 成新'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    McStatChip(icon: CupertinoIcons.heart, label: '128'),
                    const SizedBox(width: 8),
                    McStatChip(icon: CupertinoIcons.chat_bubble, label: '36'),
                  ],
                ),
              ),
              McListTile(
                title: const Text('自习室推荐'),
                subtitle: const Text('图书馆 B 区 3 楼 · 安静适合备考'),
                trailing: McStatChip(icon: CupertinoIcons.eye, label: '2.4k'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showToast(BuildContext context, String message) {
    McFeedback.showInfo(context, message: message);
  }
}

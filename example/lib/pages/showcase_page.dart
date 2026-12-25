import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

typedef _Course = ({String name, String time, String room, Color color});

/// A timetable page built only from library components, to see how they look
/// together.
class ShowcasePage extends StatefulWidget {
  const ShowcasePage({super.key});

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  static const _palette = [
    Color(0xFF6E7ABE),
    Color(0xFF70C3AC),
    Color(0xFFBA70C4),
    Color(0xFFC4A270),
    Color(0xFF72C47C),
  ];
  static const _leadTimes = [5, 10, 15, 30];

  final List<List<_Course>> _days = [
    [
      (name: '高等数学', time: '08:00-09:40', room: '教 A-201', color: _palette[0]),
      (name: '大学物理', time: '10:00-11:40', room: '教 B-105', color: _palette[1]),
      (name: '程序设计', time: '14:00-15:40', room: '实验楼 302', color: _palette[2]),
    ],
    [
      (name: '线性代数', time: '08:00-09:40', room: '教 A-108', color: _palette[3]),
      (name: '大学英语', time: '10:00-11:40', room: '教 C-204', color: _palette[4]),
    ],
  ];

  int _day = 0;
  bool _refreshing = false;
  bool _reminder = true;
  int _leadTime = 15;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _refreshing = false);
    McFeedback.showSuccess(context, message: '课表已更新');
  }

  Future<void> _delete(_Course course) async {
    final confirmed = await showMcConfirmDialog(
      context: context,
      title: '删除课程',
      message: '确定删除「${course.name}」吗？',
      cancelText: '取消',
      confirmText: '删除',
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _days[_day].remove(course));
    McFeedback.showInfo(context, message: '已删除${course.name}');
  }

  Future<void> _add() async {
    final course = await showMcBottomSheet<_Course>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      scrollable: true,
      builder: (_) => _AddCourseSheet(
        color: _palette[_days[_day].length % _palette.length],
      ),
    );
    if (course == null || !mounted) return;
    setState(() => _days[_day].add(course));
    McFeedback.showSuccess(context, message: '已添加${course.name}');
  }

  @override
  Widget build(BuildContext context) {
    final courses = _days[_day];
    return McPageScaffold(
      title: '我的课表',
      maxContentWidth: 640,
      onRefresh: _refresh,
      trailing: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: _add,
        child: const Icon(CupertinoIcons.add, semanticLabel: '添加课程'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          McSegmentedControl<int>(
            groupValue: _day,
            onValueChanged: (value) {
              if (value != null) setState(() => _day = value);
            },
            children: const {0: Text('今天'), 1: Text('明天')},
          ),
          const SizedBox(height: McSpacing.xl),
          McSection(
            header: const Text('课程'),
            trailing: McSectionAction(
              icon: CupertinoIcons.arrow_clockwise,
              label: '刷新课表',
              loading: _refreshing,
              onPressed: _refresh,
            ),
            footer: courses.isEmpty ? null : const Text('左滑课程可以删除。'),
            children: [
              if (courses.isEmpty)
                McEmpty.placeholder(
                  icon: CupertinoIcons.calendar_badge_plus,
                  title: '没有课程',
                  description: '点击右上角添加一门课',
                ),
              for (final course in courses)
                McSwipeAction(
                  key: ObjectKey(course),
                  borderRadius: BorderRadius.zero,
                  rightActions: [
                    McSwipeActionItem(
                      label: '删除',
                      icon: CupertinoIcons.trash,
                      isDestructive: true,
                      onPressed: () => _delete(course),
                    ),
                  ],
                  child: McEventTile(
                    accentColor: course.color,
                    title: course.name,
                    metaRows: [
                      [
                        McEventMeta(
                          icon: CupertinoIcons.clock,
                          label: course.time,
                        ),
                      ],
                      [
                        McEventMeta(
                          icon: CupertinoIcons.placemark,
                          label: course.room,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: McSpacing.xl),
          const McSectionHeader(title: Text('概览')),
          const Row(
            children: [
              Expanded(
                child: _OverviewCard(
                  icon: CupertinoIcons.creditcard,
                  label: '饭卡余额',
                  value: '¥86.50',
                ),
              ),
              SizedBox(width: McSpacing.sm),
              Expanded(
                child: _OverviewCard(
                  icon: CupertinoIcons.bolt,
                  label: '剩余电费',
                  value: '¥42.60',
                ),
              ),
            ],
          ),
          const SizedBox(height: McSpacing.xl),
          McSection(
            header: const Text('提醒'),
            children: [
              McListTile(
                leading: Icon(CupertinoIcons.bell, color: context.mc.primary),
                title: const Text('课前提醒'),
                trailing: McSwitch(
                  value: _reminder,
                  onChanged: (value) => setState(() => _reminder = value),
                ),
              ),
              McPopoverMenu<int>(
                enabled: _reminder,
                alignment: McPopoverMenuAlignment.end,
                width: 180,
                selectedValue: _leadTime,
                onSelected: (value) => setState(() => _leadTime = value),
                items: [
                  for (final minutes in _leadTimes)
                    McPopoverMenuItem(value: minutes, label: '$minutes 分钟'),
                ],
                child: McListTile(
                  enabled: _reminder,
                  leading: Icon(
                    CupertinoIcons.timer,
                    color: _reminder
                        ? context.mc.primary
                        : context.mc.tertiaryLabel,
                  ),
                  title: const Text('提前时间'),
                  trailing: Text('$_leadTime 分钟'),
                ),
              ),
            ],
          ),
          const SizedBox(height: McSpacing.xl),
          const McSectionHeader(title: Text('本周')),
          const _WeekGrid(colors: _palette),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    return McContextMenu(
      actions: [
        McContextMenuAction(
          label: '复制',
          icon: CupertinoIcons.doc_on_doc,
          onPressed: () => McFeedback.showInfo(context, message: '已复制 $value'),
        ),
        McContextMenuAction(
          label: '置顶',
          icon: CupertinoIcons.pin,
          onPressed: () =>
              McFeedback.showSuccess(context, message: '已置顶$label'),
        ),
        McContextMenuAction(
          label: '移除',
          icon: CupertinoIcons.trash,
          isDestructive: true,
          onPressed: () => McFeedback.showInfo(context, message: '示例卡片不能移除'),
        ),
      ],
      child: McCard.elevated(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: m.primary),
            const SizedBox(height: McSpacing.sm),
            Text(label, style: McTextStyles.footnote(context)),
            Text(value, style: McTextStyles.sectionTitle(context)),
          ],
        ),
      ),
    );
  }
}

/// Colorful blocks, so the bottom bar has something to refract.
class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.colors});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < 6; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: McSpacing.xs),
            child: Row(
              spacing: McSpacing.xs,
              children: [
                for (var day = 0; day < 5; day++)
                  Expanded(
                    child: Container(
                      height: 64,
                      decoration: BoxDecoration(
                        color: (row + day).isEven
                            ? colors[(row * 2 + day) % colors.length]
                            : context.mc.card,
                        borderRadius: BorderRadius.circular(McRadii.control),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AddCourseSheet extends StatefulWidget {
  const _AddCourseSheet({required this.color});

  final Color color;

  @override
  State<_AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends State<_AddCourseSheet> {
  String _name = '';
  String _room = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '添加课程',
          textAlign: TextAlign.center,
          style: McTextStyles.navTitle(context),
        ),
        const SizedBox(height: McSpacing.md),
        McFormSection(
          labelWidth: 48,
          children: [
            McField.text(
              label: '名称',
              placeholder: '必填',
              onChanged: (value) => setState(() => _name = value.trim()),
            ),
            McField.text(
              label: '教室',
              placeholder: '选填',
              onChanged: (value) => _room = value.trim(),
            ),
          ],
        ),
        const SizedBox(height: McSpacing.md),
        McButton.primary(
          expand: true,
          onPressed: _name.isEmpty
              ? null
              : () => Navigator.of(context).pop((
                  name: _name,
                  time: '16:00-17:40',
                  room: _room.isEmpty ? '待定' : _room,
                  color: widget.color,
                )),
          child: const Text('添加'),
        ),
      ],
    );
  }
}

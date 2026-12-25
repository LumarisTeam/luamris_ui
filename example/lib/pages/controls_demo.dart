import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class ControlsDemo extends StatefulWidget {
  const ControlsDemo({super.key});

  @override
  State<ControlsDemo> createState() => _ControlsDemoState();
}

class _ControlsDemoState extends State<ControlsDemo> {
  static const _views = ['日视图', '周视图', '月视图'];
  static const _buildings = ['教学楼 A', '教学楼 B', '图书馆', '体育馆', '学生中心'];

  int _view = 0;
  bool _reminder = true;
  double _volume = 0.6;
  double _minutes = 15;
  bool _agreed = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final matches = [
      for (final name in _buildings)
        if (name.toLowerCase().contains(_query.toLowerCase())) name,
    ];
    return McPageScaffold(
      title: '选择控件',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const McSectionHeader(title: Text('分段控件 McSegmentedControl')),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                McSegmentedControl<int>(
                  groupValue: _view,
                  onValueChanged: (value) {
                    if (value != null) setState(() => _view = value);
                  },
                  children: {
                    for (final (index, label) in _views.indexed)
                      index: Text(label),
                  },
                ),
                const SizedBox(height: McSpacing.sm),
                Text(
                  '点击切换或拖动滑块，当前为${_views[_view]}。',
                  style: McTextStyles.footnote(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: McSpacing.xl),
          McSection(
            header: const Text('开关 McSwitch'),
            children: [
              McListTile(
                title: const Text('课程提醒'),
                trailing: McSwitch(
                  value: _reminder,
                  onChanged: (value) => setState(() => _reminder = value),
                ),
              ),
              const McListTile(
                title: Text('禁用状态'),
                enabled: false,
                trailing: McSwitch(value: false, onChanged: null),
              ),
            ],
          ),
          const SizedBox(height: McSpacing.xl),
          const McSectionHeader(title: Text('滑块 McSlider')),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('连续：${(_volume * 100).round()}%', style: m.textBody),
                McSlider(
                  value: _volume,
                  onChanged: (value) => setState(() => _volume = value),
                ),
                const SizedBox(height: McSpacing.xs),
                Text('分档：提前 ${_minutes.round()} 分钟', style: m.textBody),
                McSlider(
                  value: _minutes,
                  min: 5,
                  max: 30,
                  divisions: 5,
                  onChanged: (value) => setState(() => _minutes = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: McSpacing.xl),
          const McSectionHeader(title: Text('勾选框 McCheckbox')),
          McCard.elevated(
            child: Row(
              children: [
                McCheckbox(
                  value: _agreed,
                  semanticLabel: '同意用户协议',
                  onChanged: (value) => setState(() => _agreed = value),
                ),
                Expanded(
                  child: Text(
                    _agreed ? '已同意用户协议' : '同意用户协议',
                    style: m.textBody,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: McSpacing.xl),
          const McSectionHeader(title: Text('搜索框 McSearchField')),
          McSearchField(
            placeholder: '搜索教学楼',
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          const SizedBox(height: McSpacing.sm),
          McSection(
            children: [
              if (matches.isEmpty) const McListTile(title: Text('没有匹配的教学楼')),
              for (final name in matches) McListTile(title: Text(name)),
            ],
          ),
        ],
      ),
    );
  }
}

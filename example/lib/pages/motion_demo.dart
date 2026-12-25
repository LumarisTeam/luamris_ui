import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class MotionDemo extends StatefulWidget {
  const MotionDemo({super.key});

  @override
  State<MotionDemo> createState() => _MotionDemoState();
}

class _MotionDemoState extends State<MotionDemo> {
  int _likes = 128;
  int _replayKey = 0;
  int _badgeStatus = 0;
  int _segment = 0;

  static const _segments = ['驾车', '公交', '步行', '骑行'];
  static const _etas = ['12 分钟', '26 分钟', '48 分钟', '19 分钟'];

  @override
  Widget build(BuildContext context) {
    final m = context.mc;

    return McPageScaffold(
      title: '交互动效 McMotion',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const McSectionHeader(title: Text('数字滚动 McRollingText')),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('仅滚动发生变化的字符，数值按增减方向滚动。', style: m.textMuted),
                const SizedBox(height: 14),
                Row(
                  children: [
                    McStatChip(
                      icon: CupertinoIcons.heart_fill,
                      label: '$_likes',
                      iconColor: m.hot,
                    ),
                    const SizedBox(width: 16),
                    McRollingText(
                      '$_likes',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: m.foreground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    McButton.secondary(
                      onPressed: () => setState(() => _likes -= 10),
                      child: const Text('-10'),
                    ),
                    McButton.secondary(
                      onPressed: () => setState(() => _likes--),
                      child: const Text('-1'),
                    ),
                    McButton.primary(
                      onPressed: () => setState(() => _likes++),
                      child: const Text('+1'),
                    ),
                    McButton.primary(
                      onPressed: () => setState(() => _likes += 10),
                      child: const Text('+10'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('弹簧滑动与可中断 McMotion.springTo')),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('快速连续切换选项，选中框以弹簧 B 从当前位置与速度连续转向。', style: m.textMuted),
                const SizedBox(height: 12),
                _SpringSegmentBar(
                  labels: _segments,
                  selectedIndex: _segment,
                  onSelected: (i) => setState(() => _segment = i),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('预计耗时：', style: m.textMuted),
                    McRollingText(
                      _etas[_segment],
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: m.foreground,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const McSectionHeader(title: Text('弹簧按压与徽章色过渡')),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'McAnimatedButton 使用弹簧 A 驱动按压缩放；McBadge 切换语义色时按 M 130 ms 过渡。',
                  style: m.textMuted,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    McAnimatedButton(
                      onTap: () =>
                          setState(() => _badgeStatus = (_badgeStatus + 1) % 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: ShapeDecoration(
                          color: m.primarySoft,
                          shape: McSmoothCorners.shape(
                            McRadii.navigationBorder,
                          ),
                        ),
                        child: Text(
                          '切换状态',
                          style: TextStyle(
                            color: m.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    switch (_badgeStatus) {
                      1 => const McBadge.success(child: Text('已完成')),
                      2 => const McBadge.warning(child: Text('待处理')),
                      3 => const McBadge.error(child: Text('失败')),
                      _ => const McBadge.neutral(child: Text('默认')),
                    },
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                '逐项入场 McAnimatedListItem',
                style: TextStyle(
                  color: m.secondaryLabel,
                  fontWeight: FontWeight.w600,
                ),
              ),
              McButton.ghost(
                onPressed: () => setState(() => _replayKey++),
                child: const Text('重播入场'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          KeyedSubtree(
            key: ValueKey(_replayKey),
            child: Column(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  McAnimatedListItem(
                    index: i,
                    child: McCard.flat(
                      onPressed: () => McFeedback.showInfo(
                        context,
                        message: '点击了第 ${i + 1} 项',
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.sparkles,
                            size: 18,
                            color: m.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '列表项 ${i + 1}（错开 ${i * 24} ms · E 曲线）',
                              style: m.textBody,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpringSegmentBar extends StatefulWidget {
  const _SpringSegmentBar({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<_SpringSegmentBar> createState() => _SpringSegmentBarState();
}

class _SpringSegmentBarState extends State<_SpringSegmentBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _indicator = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(covariant _SpringSegmentBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      McMotion.springTo(
        _indicator,
        widget.selectedIndex.toDouble(),
        spring: McMotion.springB,
        reduceMotion: McMotion.reduceMotionOf(context),
      );
    }
  }

  @override
  void dispose() {
    _indicator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: m.secondary,
        shape: McSmoothCorners.shape(McRadii.navigationBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = widget.labels.length;
          final slotWidth = constraints.maxWidth / count;
          return Stack(
            children: [
              AnimatedBuilder(
                animation: _indicator,
                builder: (context, _) => Transform.translate(
                  offset: Offset(_indicator.value * slotWidth, 0),
                  child: Container(
                    width: slotWidth,
                    height: 36,
                    decoration: ShapeDecoration(
                      color: m.card,
                      shape: McSmoothCorners.shape(
                        BorderRadius.circular(McRadii.sm),
                      ),
                      shadows: m.cardShadow,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < count; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.onSelected(i),
                        child: SizedBox(
                          height: 36,
                          child: Center(
                            child: Text(
                              widget.labels[i],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: widget.selectedIndex == i
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: widget.selectedIndex == i
                                    ? m.foreground
                                    : m.secondaryLabel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

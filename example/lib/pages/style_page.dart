import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

import '../settings.dart';

/// Colors and type of the library. Choices here restyle the whole example.
class StylePage extends StatelessWidget {
  const StylePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: exampleSettings,
      builder: (_, _) => McPageScaffold(
        title: '样式',
        maxContentWidth: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: McSpacing.xl,
          children: [
            _AppearanceSection(exampleSettings),
            _AccentSection(exampleSettings),
            _TypographySection(exampleSettings),
            const _ColorSections(),
            const _MetricsSection(),
          ],
        ),
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection(this.settings);

  final ExampleSettings settings;

  @override
  Widget build(BuildContext context) {
    final supported = McGlassTheme.isLiquidSupported(context);
    return McSection(
      header: const Text('外观'),
      footer: supported ? null : const Text('液态玻璃需要 iOS 26 或更高版本，当前设备始终显示毛玻璃。'),
      children: [
        McListTile(
          title: const Text('液态玻璃'),
          enabled: supported,
          trailing: McSwitch(
            value: supported && settings.liquidGlass,
            onChanged: supported
                ? (value) => settings.liquidGlass = value
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: McSegmentedControl<ExampleAppearance>(
            groupValue: settings.appearance,
            onValueChanged: (value) {
              if (value != null) settings.appearance = value;
            },
            children: {
              for (final appearance in ExampleAppearance.values)
                appearance: Text(appearance.label),
            },
          ),
        ),
      ],
    );
  }
}

class _AccentSection extends StatelessWidget {
  const _AccentSection(this.settings);

  final ExampleSettings settings;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    return McSection(
      header: const Text('主题色'),
      footer: const Text('通过 McColors.copyWith 替换 primary 和 primarySoft。'),
      children: [
        for (final accent in ExampleAccent.values)
          McListTile(
            leading: _Swatch(color: accent.of(m.brightness), radius: 10),
            title: Text(accent.label),
            trailing: accent == settings.accent
                ? Icon(
                    CupertinoIcons.checkmark,
                    color: m.primary,
                    semanticLabel: '已选择',
                  )
                : null,
            onTap: () => settings.accent = accent,
          ),
      ],
    );
  }
}

class _TypographySection extends StatelessWidget {
  const _TypographySection(this.settings);

  final ExampleSettings settings;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final styles = [
      ('大标题', 'largeTitle', McTextStyles.largeTitle(context)),
      ('页面标题', 'title', McTextStyles.title(context)),
      ('小节标题', 'sectionTitle', McTextStyles.sectionTitle(context)),
      ('导航标题', 'navTitle', McTextStyles.navTitle(context)),
      ('正文', 'callout', McTextStyles.callout(context)),
      ('副标题', 'subhead', McTextStyles.subhead(context)),
      ('脚注', 'footnote', McTextStyles.footnote(context)),
      ('标签', 'tabLabel', McTextStyles.tabLabel(context)),
    ];
    final percent = (settings.textScale * 100).round();
    return McSection(
      header: const Text('字体'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('文字大小', style: TextStyle(color: m.foreground)),
                  ),
                  Text('$percent%', style: TextStyle(color: m.secondaryLabel)),
                ],
              ),
              McSlider(
                value: settings.textScale,
                min: 0.8,
                max: 1.6,
                divisions: 8,
                onChanged: (value) => settings.textScale = value,
              ),
            ],
          ),
        ),
        for (final (label, name, style) in styles)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$label Aa 123', style: style),
                const SizedBox(height: 2),
                Text(
                  '$name · ${_number(style.fontSize!)}pt · '
                  'w${style.fontWeight!.value} · '
                  '${_number(style.letterSpacing ?? 0)}',
                  style: McTextStyles.footnote(context),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _number(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';
}

class _ColorSections extends StatelessWidget {
  const _ColorSections();

  @override
  Widget build(BuildContext context) {
    final c = context.mc.colors;
    final groups = [
      (
        '表面色',
        [
          ('groupedBackground', c.groupedBackground),
          ('card', c.card),
          ('surfaceRaised', c.surfaceRaised),
          ('surfaceMuted', c.surfaceMuted),
          ('surfaceSunken', c.surfaceSunken),
          ('separator', c.separator),
        ],
      ),
      (
        '文字色',
        [
          ('foreground', c.foreground),
          ('secondaryLabel', c.secondaryLabel),
          ('tertiaryLabel', c.tertiaryLabel),
          ('quaternaryLabel', c.quaternaryLabel),
        ],
      ),
      (
        '语义色',
        [
          ('primary', c.primary),
          ('success', c.success),
          ('warning', c.warning),
          ('destructive', c.destructive),
          ('indigo', c.indigo),
          ('purple', c.purple),
          ('pink', c.pink),
          ('cyan', c.cyan),
          ('yellow', c.yellow),
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, (title, colors)) in groups.indexed) ...[
          if (index > 0) const SizedBox(height: McSpacing.xl),
          McSection(
            header: Text(title),
            children: [
              for (final (name, color) in colors)
                McListTile(
                  leading: _Swatch(color: color),
                  title: Text(name),
                  trailing: Text(_hex(color)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static String _hex(Color color) {
    final rgb = (color.toARGB32() & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();
    return color.a == 1 ? '#$rgb' : '#$rgb · ${(color.a * 100).round()}%';
  }
}

class _MetricsSection extends StatelessWidget {
  const _MetricsSection();

  static const _spacing = [
    ('xxs', McSpacing.xxs),
    ('xs', McSpacing.xs),
    ('sm', McSpacing.sm),
    ('md', McSpacing.md),
    ('lg', McSpacing.lg),
    ('xl', McSpacing.xl),
    ('xxl', McSpacing.xxl),
  ];
  static const _radii = [
    ('control', McRadii.control),
    ('navigation', McRadii.navigation),
    ('panel', McRadii.panel),
    ('card', McRadii.card),
    ('tile', McRadii.tile),
    ('liquidCard', McRadii.liquidCard),
  ];

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        McSection(
          header: const Text('间距 McSpacing'),
          children: [
            for (final (name, value) in _spacing)
              McListTile(
                title: Text(name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: value, height: 12, color: m.primary),
                    const SizedBox(width: 12),
                    Text('${value.round()}'),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: McSpacing.xl),
        const McSectionHeader(title: Text('圆角 McRadii')),
        McCard.elevated(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final (name, value) in _radii)
                SizedBox(
                  width: 88,
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: ShapeDecoration(
                          color: m.primarySoft,
                          shape: McSmoothCorners.shape(
                            BorderRadius.circular(value),
                            side: BorderSide(color: m.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$name ${value.round()}',
                        textAlign: TextAlign.center,
                        style: McTextStyles.footnote(context),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, this.radius = 5});

  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: context.mc.border, width: 0.5),
    ),
  );
}

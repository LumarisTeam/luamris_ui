import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

class FieldsDemo extends StatefulWidget {
  const FieldsDemo({super.key});

  @override
  State<FieldsDemo> createState() => _FieldsDemoState();
}

class _FieldsDemoState extends State<FieldsDemo> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _notificationsEnabled = true;
  String? _campus;
  final List<Uint8List> _photos = [_samplePhoto(0), _samplePhoto(1)];
  int _nextPhoto = 2;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;

    return McPageScaffold(
      title: '表单 McField',
      navigationBarStyle: McNavigationBarStyle.compact,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            McFormSection(
              header: const Text('个人资料'),
              footer: const Text('用户名与邮箱用于校园账号识别与通知，单行输入在编辑时自动显示清除按钮。'),
              labelWidth: 76,
              children: [
                McField.text(
                  label: '用户名',
                  placeholder: '必填',
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                McField.text(
                  label: '邮箱',
                  placeholder: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _emailValidator,
                ),
                const McField.text(
                  label: '个人简介',
                  placeholder: '介绍一下自己（选填）',
                  maxLines: 3,
                ),
              ],
            ),

            const SizedBox(height: McSpacing.xl),

            McFormSection(
              header: const Text('账号安全'),
              footer: const Text('密码至少 6 位，轻点右侧图标可切换明文显示。'),
              labelWidth: 76,
              children: [
                McField.password(
                  controller: _passwordController,
                  label: '密码',
                  placeholder: '至少 6 位字符',
                  textInputAction: TextInputAction.next,
                  validator: _passwordValidator,
                ),
                McField.password(
                  label: '确认密码',
                  placeholder: '再次输入密码',
                  textInputAction: TextInputAction.done,
                  validator: _confirmPasswordValidator,
                ),
              ],
            ),

            const SizedBox(height: McSpacing.xl),

            McFormSection(
              header: const Text('偏好设置'),
              children: [
                const McField.text(
                  label: '展示昵称',
                  placeholder: '可选',
                  textAlign: TextAlign.end,
                ),
                McFormRow(
                  prefix: const Text('接收日程提醒'),
                  child: CupertinoSwitch(
                    value: _notificationsEnabled,
                    activeTrackColor: m.primary,
                    onChanged: (v) => setState(() => _notificationsEnabled = v),
                  ),
                ),
                McMenuTile<String>(
                  title: const Text('所在校区'),
                  placeholder: '请选择',
                  items: const [
                    McPopoverMenuItem(value: 'yanta', label: '雁塔校区'),
                    McPopoverMenuItem(value: 'caotang', label: '草堂校区'),
                    McPopoverMenuItem(value: 'huaqing', label: '华清学院'),
                  ],
                  selectedValue: _campus,
                  onSelected: (value) => setState(() => _campus = value),
                ),
                McMenuTile<int>(
                  title: const Text('学期'),
                  placeholder: '正在加载',
                  loading: true,
                  items: const [],
                  onSelected: (_) {},
                ),
              ],
            ),

            const SizedBox(height: McSpacing.xl),

            McSectionHeader(title: Text('问题截图 ${_photos.length}/4')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: McSpacing.md),
              child: McImagePickerGrid(
                images: [for (final photo in _photos) MemoryImage(photo)],
                maxCount: 4,
                onAdd: () =>
                    setState(() => _photos.add(_samplePhoto(_nextPhoto++))),
                onRemove: (index) => setState(() => _photos.removeAt(index)),
                addLabel: '添加图片',
                addSemanticLabel: '添加图片',
                removeSemanticLabel: '移除图片',
              ),
            ),

            const SizedBox(height: McSpacing.xl),

            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                bottom: McSpacing.xs,
              ),
              child: Text(
                '独立填充样式（对话框 / 快捷输入）',
                style: McTextStyles.footnote(context),
              ),
            ),
            McCard.elevated(
              child: McField.text(
                label: '邀请码',
                placeholder: '输入 8 位邀请码',
                helper: '在 McFormSection 之外自动使用独立填充样式，聚焦时高亮边框。',
                prefix: const Icon(CupertinoIcons.ticket),
              ),
            ),

            const SizedBox(height: McSpacing.xl),

            McButton.primary(
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  McFeedback.showSuccess(context, message: '表单验证通过！');
                }
              },
              child: const Text('提交表单'),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return '此字段不能为空';
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return '邮箱不能为空';
    if (!value.contains('@')) return '请输入有效的邮箱地址';
    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) return '请输入密码';
    if (value.length < 6) return '密码长度至少为 6 位';
    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) return '请再次输入密码';
    if (value != _passwordController.text) return '两次输入的密码不一致';
    return null;
  }
}

/// A tiny 2x2 bitmap in place of a picked photo.
Uint8List _samplePhoto(int index) {
  final color = HSVColor.fromAHSV(1, index * 67 % 360, 0.55, 0.95).toColor();
  final header = ByteData(54)
    ..setUint16(0, 0x424D)
    ..setUint32(2, 70, Endian.little)
    ..setUint32(10, 54, Endian.little)
    ..setUint32(14, 40, Endian.little)
    ..setInt32(18, 2, Endian.little)
    ..setInt32(22, 2, Endian.little)
    ..setUint16(26, 1, Endian.little)
    ..setUint16(28, 24, Endian.little);
  List<int> pixel(double shade) => [
    for (final channel in [color.b, color.g, color.r])
      (channel * shade * 255).round(),
  ];
  return Uint8List.fromList([
    ...header.buffer.asUint8List(),
    ...pixel(0.6), ...pixel(0.75), 0, 0, //
    ...pixel(0.85), ...pixel(1), 0, 0,
  ]);
}

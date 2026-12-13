import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

/// Local verification demo. No code or account data is sent to a service.
class CodeFieldDemo extends StatefulWidget {
  const CodeFieldDemo({super.key});

  @override
  State<CodeFieldDemo> createState() => _CodeFieldDemoState();
}

class _CodeFieldDemoState extends State<CodeFieldDemo> {
  static const _exampleCode = '204861';
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _verification;
  int _revision = 0;
  McCodeStatus _status = McCodeStatus.idle;
  String? _statusCode;
  bool _resent = false;

  void _edited(String _) {
    _verification?.cancel();
    _revision++;
    setState(() {
      _status = McCodeStatus.idle;
      _statusCode = null;
      _resent = false;
    });
  }

  void _verify(String code) {
    _verification?.cancel();
    final revision = ++_revision;
    setState(() {
      _status = McCodeStatus.verifying;
      _statusCode = code;
    });
    // A fixed pause makes the verifying state visible in this local demo only.
    _verification = Timer(const Duration(milliseconds: 800), () {
      if (!mounted || revision != _revision || _controller.text != code) return;
      setState(
        () => _status = code == _exampleCode
            ? McCodeStatus.success
            : McCodeStatus.error,
      );
      if (_status == McCodeStatus.success) _focus.unfocus();
    });
  }

  void _reset({bool resend = false}) {
    _verification?.cancel();
    _revision++;
    _controller.clear();
    setState(() {
      _status = McCodeStatus.idle;
      _statusCode = null;
      _resent = resend;
    });
    _focus.requestFocus();
  }

  void _fillExample() {
    _reset();
    _controller.value = const TextEditingValue(
      text: _exampleCode,
      selection: TextSelection.collapsed(offset: 6),
    );
  }

  @override
  void dispose() {
    _verification?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final message = switch (_status) {
      McCodeStatus.idle => _resent ? '已模拟重新发送，请输入验证码。' : '输入六位数字后自动验证。',
      McCodeStatus.verifying => '正在验证…',
      McCodeStatus.error => '验证码不正确，点选任意一位即可修改。',
      McCodeStatus.success => '验证成功，可以重新体验。',
    };
    final color = switch (_status) {
      McCodeStatus.error => m.destructive,
      McCodeStatus.success => m.success,
      _ => m.secondaryLabel,
    };
    return McPageScaffold(
      title: '数字验证码',
      navigationBarStyle: McNavigationBarStyle.compact,
      maxContentWidth: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('验证你的账号', style: m.textTitle),
          const SizedBox(height: 8),
          Text('演示验证码为 204861，输入其他六位数字可体验失败重试。', style: m.textMuted),
          const SizedBox(height: 24),
          McCard.elevated(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                McCodeField(
                  controller: _controller,
                  focusNode: _focus,
                  semanticLabel: '六位数字验证码',
                  status: _status,
                  statusCode: _statusCode,
                  onChanged: _edited,
                  onCompleted: _verify,
                  footer: Align(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      onPressed: () => _reset(resend: true),
                      child: const Text('重新发送'),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: AnimatedSwitcher(
                    duration: McMotion.reduceMotionOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 140),
                    child: Text(
                      message,
                      key: ValueKey(message),
                      textAlign: TextAlign.center,
                      style: m.textBody.copyWith(color: color),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              McButton.secondary(
                onPressed: _fillExample,
                child: const Text('填入示例'),
              ),
              McButton.ghost(onPressed: _reset, child: const Text('清空重试')),
            ],
          ),
          const SizedBox(height: 24),
          Text('试试这些操作', style: m.textSection),
          const SizedBox(height: 8),
          Text(
            '连续输入，观察焦点框跨过分隔符；点选已填数字进行替换；长按格子粘贴六位数字。验证过程中也可清空或重新发送。',
            style: m.textMuted,
          ),
          const SizedBox(height: 12),
          Text('这是本地演示，不会发送短信或请求服务器。动画跟随系统的“减少动态效果”设置。', style: m.textMuted),
        ],
      ),
    );
  }
}

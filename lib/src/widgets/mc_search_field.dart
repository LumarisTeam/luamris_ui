import 'package:cupertino_ui/cupertino_ui.dart';

import '../theme/mc_context.dart';
import '../theme/mc_glass.dart';

/// Search field: a 44pt capsule with Liquid Glass, otherwise the classic
/// [CupertinoSearchTextField].
class McSearchField extends StatelessWidget {
  const McSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final m = context.mc;
    final liquid = McGlassTheme.isLiquid(context);
    return CupertinoSearchTextField(
      controller: controller,
      focusNode: focusNode,
      placeholder: placeholder,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: TextStyle(color: m.foreground, fontSize: 16),
      placeholderStyle: TextStyle(color: m.secondaryLabel, fontSize: 16),
      borderRadius: BorderRadius.circular(liquid ? 22 : 10),
      backgroundColor: McGlass.trackFillOf(context),
      padding: liquid
          ? const EdgeInsetsDirectional.fromSTEB(6, 11, 6, 11)
          : const EdgeInsetsDirectional.fromSTEB(5.5, 8, 5.5, 8),
      prefixInsets: EdgeInsetsDirectional.only(start: liquid ? 14 : 6),
      suffixInsets: EdgeInsetsDirectional.only(end: liquid ? 12 : 5),
    );
  }
}

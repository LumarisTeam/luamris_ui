import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

enum ExampleAppearance {
  system('跟随系统'),
  light('浅色'),
  dark('深色');

  const ExampleAppearance(this.label);

  final String label;
}

enum ExampleAccent {
  blue('蓝色', Color(0xFF007AFF), Color(0xFF0A84FF)),
  green('绿色', Color(0xFF248A3D), Color(0xFF30D158)),
  orange('橙色', Color(0xFFC93400), Color(0xFFFF9F0A)),
  purple('紫色', Color(0xFF8944AB), Color(0xFFBF5AF2)),
  pink('粉色', Color(0xFFD30F45), Color(0xFFFF375F));

  const ExampleAccent(this.label, this.light, this.dark);

  final String label;
  final Color light;
  final Color dark;

  Color of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

/// Style choices of the example, applied to the whole app in `main.dart`.
class ExampleSettings extends ChangeNotifier {
  bool _liquidGlass = true;
  bool get liquidGlass => _liquidGlass;
  set liquidGlass(bool value) {
    _liquidGlass = value;
    notifyListeners();
  }

  ExampleAppearance _appearance = ExampleAppearance.system;
  ExampleAppearance get appearance => _appearance;
  set appearance(ExampleAppearance value) {
    _appearance = value;
    notifyListeners();
  }

  ExampleAccent _accent = ExampleAccent.blue;
  ExampleAccent get accent => _accent;
  set accent(ExampleAccent value) {
    _accent = value;
    notifyListeners();
  }

  /// Multiplies the system text size.
  double _textScale = 1;
  double get textScale => _textScale;
  set textScale(double value) {
    _textScale = value;
    notifyListeners();
  }

  McColors colorsFor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = dark ? McColors.dark : McColors.light;
    if (accent == ExampleAccent.blue) return base;
    final primary = accent.of(brightness);
    return base.copyWith(
      primary: primary,
      primarySoft: primary.withValues(alpha: dark ? 0.15 : 0.12),
    );
  }
}

final exampleSettings = ExampleSettings();

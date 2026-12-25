import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';

import 'pages/shell_page.dart';
import 'settings.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => ListenableBuilder(
        listenable: exampleSettings,
        child: child,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final brightness = switch (exampleSettings.appearance) {
            ExampleAppearance.system => media.platformBrightness,
            ExampleAppearance.light => Brightness.light,
            ExampleAppearance.dark => Brightness.dark,
          };
          return MediaQuery(
            data: media.copyWith(
              platformBrightness: brightness,
              textScaler: exampleSettings.textScale == 1
                  ? null
                  : TextScaler.linear(
                      media.textScaler.scale(16) /
                          16 *
                          exampleSettings.textScale,
                    ),
            ),
            child: McGlassTheme(
              style: exampleSettings.liquidGlass
                  ? McGlassStyle.liquid
                  : McGlassStyle.frosted,
              child: McThemeData.wrap(
                colors: exampleSettings.colorsFor(brightness),
                child: child!,
              ),
            ),
          );
        },
      ),
      home: const ShellPage(),
    );
  }
}

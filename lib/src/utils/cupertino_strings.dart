import 'package:cupertino_ui/cupertino_ui.dart';

/// Gives [child] default Cupertino strings when the app has none, such as in a
/// [WidgetsApp] or a host app without `cupertino_ui` localizations.
Widget withCupertinoStrings(BuildContext context, Widget child) {
  if (Localizations.of<CupertinoLocalizations>(
        context,
        CupertinoLocalizations,
      ) !=
      null) {
    return child;
  }
  // Keep the app's text direction across the localization boundary.
  final wrapped = Directionality(
    textDirection: Directionality.of(context),
    child: child,
  );
  if (Localizations.maybeLocaleOf(context) != null) {
    return Localizations.override(
      context: context,
      delegates: const [DefaultCupertinoLocalizations.delegate],
      child: wrapped,
    );
  }
  return Localizations(
    locale: const Locale('en', 'US'),
    delegates: const [
      DefaultCupertinoLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    child: wrapped,
  );
}

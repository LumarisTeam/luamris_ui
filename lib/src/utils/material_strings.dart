import 'package:material_ui/material_ui.dart';

/// Gives [child] default Material strings when the app has none, as in a
/// CupertinoApp. Material bars insist on them.
Widget withMaterialStrings(BuildContext context, Widget child) =>
    Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) !=
        null
    ? child
    : Localizations.override(
        context: context,
        delegates: const [DefaultMaterialLocalizations.delegate],
        // The override brings its own text direction; keep the app's.
        child: Directionality(
          textDirection: Directionality.of(context),
          child: child,
        ),
      );

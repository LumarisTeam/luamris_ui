import 'package:material_ui/material_ui.dart';

import 'mc_context.dart';

/// Typography scale for the design system.
///
/// All methods require a [BuildContext] because colors are resolved
/// from the ambient [McColors] [ThemeExtension] via [context.mc].
abstract final class McTextStyles {
  /// Hero / large display text — 32px, weight 800.
  static TextStyle hero(BuildContext context) => TextStyle(
    fontSize: 32,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: context.mc.foreground,
    letterSpacing: -0.5,
  );

  /// Page / section title — 24px, weight 700.
  static TextStyle title(BuildContext context) => TextStyle(
    fontSize: 24,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: context.mc.foreground,
    letterSpacing: -0.4,
  );

  /// Sub-section title — 18px, weight 700.
  static TextStyle sectionTitle(BuildContext context) => TextStyle(
    fontSize: 18,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: context.mc.foreground,
    letterSpacing: -0.2,
  );

  /// Body text — 16px, normal weight.
  static TextStyle body(BuildContext context) =>
      TextStyle(fontSize: 16, height: 1.5, color: context.mc.foreground);

  /// Muted / caption text — 14px, normal weight.
  static TextStyle muted(BuildContext context) =>
      TextStyle(fontSize: 14, height: 1.4, color: context.mc.mutedForeground);

  /// Label / badge text — 12px, weight 600.
  static TextStyle label(BuildContext context) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: context.mc.mutedForeground,
  );

  // ── Apple HIG optical typography scale ────────────────────────────────────

  /// Large navigation title — 34pt, bold, `+0.38` tracking.
  static TextStyle largeTitle(BuildContext context) => TextStyle(
    fontSize: 34,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: context.mc.foreground,
    letterSpacing: 0.38,
  );

  /// Persistent navigation bar title — 17pt, semibold, `-0.41` tracking.
  static TextStyle navTitle(BuildContext context) => TextStyle(
    fontSize: 17,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: context.mc.foreground,
    letterSpacing: -0.41,
  );

  /// Callout — 16pt, regular, `-0.32` tracking.
  static TextStyle callout(BuildContext context) => TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: context.mc.foreground,
    letterSpacing: -0.32,
  );

  /// Subhead / small action — 15pt, regular, `-0.23` tracking.
  static TextStyle subhead(BuildContext context) => TextStyle(
    fontSize: 15,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: context.mc.foreground,
    letterSpacing: -0.23,
  );

  /// Footnote / secondary metadata — 13pt, regular, `-0.08` tracking.
  static TextStyle footnote(BuildContext context) => TextStyle(
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w400,
    color: context.mc.mutedForeground,
    letterSpacing: -0.08,
  );

  /// Tab bar label — 10pt, medium, `-0.24` tracking.
  static TextStyle tabLabel(BuildContext context) => TextStyle(
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: context.mc.mutedForeground,
    letterSpacing: -0.24,
  );
}

import 'package:cupertino_ui/cupertino_ui.dart';

/// Spacing and structural layout tokens calibrated to Apple's 8-point grid
/// and Human Interface Guidelines (HIG).
abstract final class McSpacing {
  McSpacing._();

  // ── 8-point base scale ────────────────────────────────────────────────────

  /// Micro spacing — 4pt (tight icon/text gaps).
  static const double xxs = 4.0;

  /// Extra-small spacing — 8pt (compact padding, adjacent controls).
  static const double xs = 8.0;

  /// Small spacing — 12pt (list icon-to-title, compact card gap).
  static const double sm = 12.0;

  /// Standard spacing — 16pt (page edge margin on phones, standard inset).
  static const double md = 16.0;

  /// Large spacing — 20pt (inset-grouped list margin, dialog edge padding).
  static const double lg = 20.0;

  /// Extra-large spacing — 24pt (tablet/desktop page padding, section gap).
  static const double xl = 24.0;

  /// Macro spacing — 32pt (major structural separation).
  static const double xxl = 32.0;

  // ── Apple HIG structural metrics ──────────────────────────────────────────

  /// Minimum interactive tap target dimension (44pt × 44pt).
  static const double minTouchTarget = kMinInteractiveDimensionCupertino;

  /// Standard persistent navigation bar height (44pt).
  static const double navBarHeight = kMinInteractiveDimensionCupertino;

  /// Additional height for an expanded large-title navigation bar (52pt).
  static const double largeTitleExtension = 52.0;

  /// Total expanded large-title navigation bar height (96pt).
  static const double largeNavBarHeight = navBarHeight + largeTitleExtension;

  /// Standard iOS bottom tab bar height excluding safe area (50pt).
  static const double tabBarHeight = 50.0;

  /// Embedded navigation-bar search field height (36pt).
  static const double searchFieldHeight = 36.0;

  /// Top gap ratio of a card-style modal sheet relative to viewport height.
  static const double sheetTopGapRatio = 0.08;

  /// Scale reduction applied to the background route under a modal sheet.
  static const double sheetScaleFactor = 0.0835;

  /// Default divider leading indent for grouped list rows without a leading
  /// widget (16pt).
  static const double listDividerIndent = 16.0;

  /// Default divider leading indent for grouped list rows with a leading
  /// icon/avatar (16pt padding + 28pt leading + 12pt gap = 56pt).
  static const double listDividerIndentWithLeading = 56.0;

  /// Standard inset-grouped section margin.
  static const EdgeInsets listGroupMargin = EdgeInsets.fromLTRB(16, 16, 16, 10);
}

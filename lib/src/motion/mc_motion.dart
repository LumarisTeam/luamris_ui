import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Shared motion tokens for the Luamris design system.
///
/// The curves intentionally avoid overshoot: state changes use
/// [Curves.easeInOutCubic], while entrances and press feedback use
/// [Curves.easeOutCubic]. These values are design choices, not Apple-defined
/// constants.
abstract final class McMotion {
  McMotion._();

  /// Whether the platform asks apps to minimize motion.
  ///
  /// Custom animations should collapse their duration to [Duration.zero] when
  /// this returns `true`:
  ///
  /// ```dart
  /// AnimatedContainer(
  ///   duration: McMotion.reduceMotionOf(context)
  ///       ? Duration.zero
  ///       : McMotion.standard,
  ///   curve: McMotion.defaultCurve,
  /// )
  /// ```
  ///
  /// iOS Reduce Motion is only reported through
  /// `AccessibilityFeatures.reduceMotion`; it does not set
  /// [MediaQueryData.disableAnimations].
  static bool reduceMotionOf(BuildContext context) =>
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
      (View.maybeOf(context)
              ?.platformDispatcher
              .accessibilityFeatures
              .reduceMotion ??
          false);

  // ── Durations ─────────────────────────────────────────────────────────────

  /// Fast — micro-interactions such as button presses (~120 ms).
  static const Duration fast = Duration(milliseconds: 120);

  /// Standard — most UI transitions such as cards and list items (~240 ms).
  static const Duration standard = Duration(milliseconds: 240);

  /// Medium — heavier page-content transitions (~320 ms).
  static const Duration medium = Duration(milliseconds: 320);

  /// Slow — attention-grabbing effects such as progress or completion
  /// (~480 ms).
  static const Duration slow = Duration(milliseconds: 480);

  /// Extra slow — continuous changes such as value counters (~1000 ms).
  static const Duration extraSlow = Duration(milliseconds: 1000);

  // ── Curves ────────────────────────────────────────────────────────────────

  /// Standard ease-in-out, for state changes.
  static const Curve defaultCurve = Curves.easeInOutCubic;

  /// Ease-out, for entrances (elements appearing).
  static const Curve easeOut = Curves.easeOutCubic;

  /// Ease-in, for exits (elements disappearing).
  static const Curve easeIn = Curves.easeInCubic;

  /// Legacy alias — resolves to [easeOut] (no overshoot).
  static const Curve spring = Curves.easeOutCubic;

  /// Smooth ease-out, for continuously changing animations.
  static const Curve smooth = Curves.easeOutQuart;

  // ── Interaction-motion curves (flutter-interaction-motion) ────────────────

  /// E — entrances, short travel. `Cubic(0.16, 1, 0.3, 1)`.
  static const Curve curveE = Cubic(0.16, 1, 0.3, 1);

  /// X — exits and retractions. `Cubic(0.4, 0, 1, 1)`.
  static const Curve curveX = Cubic(0.4, 0, 1, 1);

  /// M — colour, path and rest-to-rest movement. `Cubic(0.4, 0, 0.2, 1)`.
  static const Curve curveM = Cubic(0.4, 0, 0.2, 1);

  // ── Springs (mass 1) ──────────────────────────────────────────────────────

  /// A — focus frame, lift, snap-back (~126 ms).
  static const SpringDescription springA = SpringDescription(
    mass: 1,
    stiffness: 1200,
    damping: 60,
  );

  /// B — sliders, menus, indicators (~148 ms).
  static const SpringDescription springB = SpringDescription(
    mass: 1,
    stiffness: 800,
    damping: 48,
  );

  /// C — height, row displacement, text reflow (~208 ms).
  static const SpringDescription springC = SpringDescription(
    mass: 1,
    stiffness: 500,
    damping: 40,
  );

  /// D — small icons and check emphasis (~242 ms, ~7% overshoot).
  static const SpringDescription springD = SpringDescription(
    mass: 1,
    stiffness: 620,
    damping: 32,
  );

  /// F — large cards and cross-container moves (~277 ms).
  static const SpringDescription springF = SpringDescription(
    mass: 1,
    stiffness: 360,
    damping: 36,
  );

  // ── Apple Cupertino durations & curves (iOS 17/18 HIG) ────────────────────

  /// Standard iOS push/pop page transition duration (500 ms).
  static const Duration applePageDuration = Duration(milliseconds: 500);

  /// Standard iOS sheet presentation duration (500 ms).
  static const Duration appleSheetDuration = Duration(milliseconds: 500);

  /// Standard iOS modal popup / action sheet duration (335 ms).
  static const Duration appleModalDuration = Duration(milliseconds: 335);

  /// Primary iOS page & sheet transition curve (`fastEaseInToSlowEaseOut`).
  static const Curve applePageCurve = Curves.fastEaseInToSlowEaseOut;

  /// Secondary parallax & modal enter curve (`linearToEaseOut`).
  static const Curve appleParallaxCurve = Curves.linearToEaseOut;

  /// Symmetrical exit curve paired with [appleParallaxCurve].
  static const Curve appleParallaxReverseCurve = Curves.easeInToLinear;

  // ── Apple Cupertino springs (calibrated from iOS 17/18 CASpringAnimation) ─

  /// Standard iOS critically damped spring used by Cupertino dialogs and
  /// modal sheets (damping ratio 1.0, ~404 ms settle).
  static const SpringDescription appleStandard = SpringDescription(
    mass: 1,
    stiffness: 522.35,
    damping: 45.7099552,
  );

  /// Underdamped momentum spring for gesture-released cards and sheets
  /// (damping ratio 0.8, subtle overshoot only when propelled by a flick).
  static final SpringDescription appleMomentum =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 380, ratio: 0.8);

  /// Stop tolerance paired with [appleStandard] to match iOS settle timing.
  static const Tolerance appleStandardTolerance = Tolerance(velocity: 0.03);

  /// Critically damped spring used by iOS sliding segmented controls
  /// (damping ratio 1.0, ~412 ms settle).
  static const SpringDescription appleSegmented = SpringDescription(
    mass: 1,
    stiffness: 503.551,
    damping: 44.8799,
  );

  /// iOS 18.5 menu open spring — gentle bounce (337 ms, bounce 0.2).
  static final SpringDescription applePopoverOpen =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 337),
        bounce: 0.2,
      );

  /// iOS 18.5 menu close spring — critically damped (409 ms, no bounce).
  static final SpringDescription applePopoverClose =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 409),
      );

  /// Retargets [controller] (ideally [AnimationController.unbounded]) to
  /// [target] with [spring], keeping its current value and velocity (or an
  /// explicit gesture release [velocity]) so an interrupted animation never
  /// restarts from zero.
  static void springTo(
    AnimationController controller,
    double target, {
    SpringDescription spring = springB,
    double? velocity,
    Tolerance? tolerance,
    bool reduceMotion = false,
  }) {
    if (reduceMotion) {
      controller.value = target;
      return;
    }
    controller.animateWith(
      SpringSimulation(
        spring,
        controller.value,
        target,
        velocity ?? controller.velocity,
        tolerance: tolerance ?? Tolerance.defaultTolerance,
      ),
    );
  }

  /// Projects the resting offset of a gesture from its release velocity
  /// (in logical pixels per second), matching Apple's *Designing Fluid
  /// Interfaces* exponential deceleration formula.
  ///
  /// Use [decelerationRate] `0.998` for standard scroll/sheet momentum and
  /// `0.99` for snappier snapping.
  static double project(
    double velocityPxPerSec, {
    double decelerationRate = 0.998,
  }) {
    assert(decelerationRate > 0 && decelerationRate < 1);
    return (velocityPxPerSec / 1000.0) *
        decelerationRate /
        (1.0 - decelerationRate);
  }

  /// Progressive rubber-band resistance for dragging past a boundary.
  ///
  /// [overshoot] is the raw signed distance past the boundary, [dimension] is
  /// the reference extent (e.g. viewport height or sidebar min width), and
  /// [constant] defaults to Apple's `0.55`.
  static double rubberBand(
    double overshoot,
    double dimension, {
    double constant = 0.55,
  }) {
    if (dimension <= 0 || overshoot == 0) return 0;
    final absOvershoot = overshoot.abs();
    final resisted =
        (absOvershoot * dimension * constant) /
        (dimension + constant * absOvershoot);
    return overshoot.isNegative ? -resisted : resisted;
  }

  // ── List entrance ─────────────────────────────────────────────────────────

  /// Per-item stagger while a list enters.
  static const Duration listItemDelay = Duration(milliseconds: 24);

  /// Upper bound for the stagger delay.
  static const Duration listItemMaxDelay = Duration(milliseconds: 120);

  /// Entrance duration for list items.
  static const Duration listItemDuration = standard;

  /// Stagger delay for [index], capped at [listItemMaxDelay].
  static Duration getListItemDelay(int index) {
    final Duration delay = listItemDelay * (index < 0 ? 0 : index);
    return delay > listItemMaxDelay ? listItemMaxDelay : delay;
  }

  // ── Offsets ───────────────────────────────────────────────────────────────

  /// Vertical travel for list-item entrances — 8 logical pixels.
  static const double slideOffset = 8.0;

  /// Vertical travel for card entrances — 12 logical pixels.
  static const double cardSlideOffset = 12.0;

  // ── Scale ─────────────────────────────────────────────────────────────────

  /// Scale while a control is pressed.
  static const double pressScale = 0.98;

  /// Initial scale for card entrances (no scaling by default).
  static const double cardInitialScale = 1.0;

  /// Scale used while hovering (no scaling by default).
  static const double hoverScale = 1.0;

  // ── Opacity ───────────────────────────────────────────────────────────────

  /// Opacity of disabled controls.
  static const double disabledOpacity = 0.4;

  /// Opacity of secondary elements.
  static const double secondaryOpacity = 0.6;
}

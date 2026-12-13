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
  static bool reduceMotionOf(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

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

  // ── Apple Cupertino springs (calibrated from iOS 17/18 CASpringAnimation) ─

  /// Standard iOS critically damped spring used by Cupertino dialogs and
  /// modal sheets (damping ratio 1.0, ~404 ms settle).
  static const SpringDescription appleStandard = SpringDescription(
    mass: 1,
    stiffness: 522.35,
    damping: 45.7099552,
  );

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
  /// [target] with [spring], keeping its current value and velocity so an
  /// interrupted animation never restarts from zero.
  static void springTo(
    AnimationController controller,
    double target, {
    SpringDescription spring = springB,
    bool reduceMotion = false,
  }) {
    if (reduceMotion) {
      controller.value = target;
      return;
    }
    controller.animateWith(
      SpringSimulation(spring, controller.value, target, controller.velocity),
    );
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

import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Single source of truth for timing, curves, springs, and accessibility.
abstract final class Motion {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration page = Duration(milliseconds: 460);
  static const Duration hero = Duration(milliseconds: 560);
  static const Duration long = Duration(milliseconds: 850);
  static const Duration staggerStep = Duration(milliseconds: 55);
  static const Duration successHold = Duration(milliseconds: 900);

  /// Effectively instant duration used when reduced motion is active.
  static const Duration none = Duration(milliseconds: 1);

  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve enter = Cubic(0.05, 0.7, 0.1, 1.0);
  static const Curve exit = Cubic(0.3, 0.0, 0.8, 0.15);
  static const Curve overshoot = Cubic(0.34, 1.56, 0.64, 1.0);

  static final SpringDescription spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 380,
    ratio: 0.82,
  );

  static final SpringDescription bouncy = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 300,
    ratio: 0.6,
  );

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) => reduced(context) ? none : d;
}

/// Shared haptic vocabulary across all screens.
abstract final class Haptics {
  static void tap() => unawaited(HapticFeedback.lightImpact());
  static void selection() => unawaited(HapticFeedback.selectionClick());
  static void success() => unawaited(HapticFeedback.mediumImpact());
  static void error() => unawaited(HapticFeedback.heavyImpact());
}

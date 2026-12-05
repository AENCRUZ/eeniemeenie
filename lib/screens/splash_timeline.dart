import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// Where everything on the splash screen is at a moment of its animation.
///
/// The timings are the approved preview's (the canvas "EenieMeenie animated
/// splash preview", recorded in design/DESIGN.md, "Splash animation"). The star
/// is in place from the first frame, where the native splash drew it, so the
/// hand-over does not jump.
class SplashPose {
  const SplashPose({
    required this.starScale,
    required this.starTurns,
    required this.starLift,
    required this.eyeSpin,
    required this.glow,
    required this.wordmarkOpacity,
    required this.wordmarkRise,
    required this.taglineOpacity,
    required this.taglineRise,
    required this.sparkles,
    required this.dotLifts,
  });

  /// How long the animation runs: the 2 s splash plus the 300 ms fade to Home.
  static const Duration length = Duration(milliseconds: 2300);

  /// The still picture shown when the system asks for reduced motion: the
  /// static mockup (design/mockups/Splash.html).
  static const SplashPose still = SplashPose(
    starScale: 1,
    starTurns: 0,
    starLift: 0,
    eyeSpin: 0,
    glow: 0.55,
    wordmarkOpacity: 1,
    wordmarkRise: 0,
    taglineOpacity: 1,
    taglineRise: 0,
    sparkles: [SparklePose.full, SparklePose.full, SparklePose.full, SparklePose.full],
    dotLifts: [0, 0, 0],
  );

  /// Star size, 1 = as in the mockup.
  final double starScale;

  /// Star sway, in turns (negative = anticlockwise).
  final double starTurns;

  /// How far the star floats up, in dp.
  final double starLift;

  /// Rotation of the spiral eyes, in radians.
  final double eyeSpin;

  /// Glow behind the star (0–1).
  final double glow;

  final double wordmarkOpacity;

  /// dp below its place (12 → 0).
  final double wordmarkRise;

  final double taglineOpacity;
  final double taglineRise;

  /// The four sparkles, in mockup order.
  final List<SparklePose> sparkles;

  /// The three loading dots, how far each hops up in dp.
  final List<double> dotLifts;

  /// The pose [ms] milliseconds after the splash appears.
  factory SplashPose.at(double ms) {
    return SplashPose(
      starScale: _keyframes(ms, _popTimes, _popValues, _popCurves),
      starTurns: _keyframes(ms, _swayTimes, _swayDegrees, null) / 360,
      starLift: _keyframes(ms, _liftTimes, _liftValues, null),
      eyeSpin: 2 * math.pi * ms / _eyeTurnMs,
      glow: 0.55 + 0.45 * math.pow(math.sin(math.pi * ms / _glowCycleMs), 2),
      wordmarkOpacity: _rise(ms, 156, 468),
      wordmarkRise: _riseDistance * (1 - _rise(ms, 156, 468)),
      taglineOpacity: _rise(ms, 260, 572),
      taglineRise: _riseDistance * (1 - _rise(ms, 260, 572)),
      sparkles: [for (final lead in _sparkleLeadMs) SparklePose.twinkle((ms + lead) / _sparkleCycleMs)],
      dotLifts: [for (var i = 0; i < 3; i++) _dotLift(ms - i * _dotStepMs)],
    );
  }

  // Pop: 1 → 112% → 95% → 100% over the first 470 ms.
  static const _popTimes = <double>[0.0, 156, 312, 468];
  static const _popValues = <double>[1.0, 1.12, 0.95, 1];
  static const _popCurves = [Curves.easeOutCubic, Curves.easeInOut, Curves.easeOut];

  // Dizzy sway, then still from 2 s.
  static const _swayTimes = <double>[468.0, 780, 1092, 1404, 1716, 2002];
  static const _swayDegrees = <double>[0.0, -8, 7, -6, 4, 0];

  // A 4 dp float up and back during the sway.
  static const _liftTimes = <double>[468.0, 1248, 2002];
  static const _liftValues = <double>[0.0, 4, 0];

  static const double _eyeTurnMs = 900;
  static const double _glowCycleMs = 1300;
  static const double _riseDistance = 12;
  static const double _sparkleCycleMs = 1600;
  static const _sparkleLeadMs = <double>[0.0, 500, 1000, 300];
  static const double _dotCycleMs = 600;
  static const double _dotStepMs = 120;
  static const double _dotHop = 6;

  /// Piecewise interpolation; before the first time the first value, after the
  /// last the last. [curves] has one entry per segment (null: ease in-out).
  static double _keyframes(double ms, List<double> times, List<double> values, List<Curve>? curves) {
    if (ms <= times.first) return values.first;
    for (var i = 0; i < times.length - 1; i++) {
      if (ms <= times[i + 1]) {
        final t = (ms - times[i]) / (times[i + 1] - times[i]);
        final curve = curves?[i] ?? Curves.easeInOut;
        return values[i] + (values[i + 1] - values[i]) * curve.transform(t);
      }
    }
    return values.last;
  }

  static double _rise(double ms, double start, double end) =>
      Curves.easeOutCubic.transform(((ms - start) / (end - start)).clamp(0.0, 1.0));

  /// A hop: up 6 dp in the first 30% of each 600 ms cycle, down by 60%, then rest.
  static double _dotLift(double ms) {
    if (ms < 0) return 0;
    final p = (ms % _dotCycleMs) / _dotCycleMs;
    if (p < 0.3) return _dotHop * Curves.easeInOut.transform(p / 0.3);
    if (p < 0.6) return _dotHop * (1 - Curves.easeInOut.transform((p - 0.3) / 0.3));
    return 0;
  }
}

/// One sparkle's twinkle: size and opacity.
class SparklePose {
  const SparklePose(this.scale, this.opacity);

  /// [cycles] since its twinkle started: smallest and faintest at whole numbers,
  /// full at the halves.
  factory SparklePose.twinkle(double cycles) {
    final t = 0.5 - 0.5 * math.cos(2 * math.pi * cycles);
    return SparklePose(0.7 + 0.3 * t, 0.55 + 0.45 * t);
  }

  static const full = SparklePose(1, 1);

  final double scale;
  final double opacity;
}

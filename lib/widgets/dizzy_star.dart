import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'decorations.dart';

/// The dizzy star on the splash screen: glow, body and two spiral eyes, drawn
/// as separate layers so the eyes can spin and the glow can breathe.
///
/// All three SVGs share one 116 × 116 unit frame (viewBox -8 -8 116 116), with
/// the star's centre at (50, 50), so the widget's centre is the star's centre.
/// Pure picture: the splash screen decides [spin] and [glow] over time.
class DizzyStar extends StatelessWidget {
  const DizzyStar({super.key, this.size = 140, this.spin = 0, this.glow = restingGlow});

  /// Width and height of the whole frame, glow included.
  final double size;

  /// Rotation of both spiral eyes, in radians.
  final double spin;

  /// Opacity of the soft glow behind the star (0–1).
  final double glow;

  /// Glow at rest (also the native splash picture).
  static const double restingGlow = 0.55;

  // Measurements in SVG units (see the comment above).
  static const double _frame = 116;
  static const double _origin = -8;
  static const double _eyeBox = 15;
  static const double _glowBlur = 2.6;
  static const List<Offset> _eyes = [Offset(38.4, 44.6), Offset(60.2, 41.4)];

  @override
  Widget build(BuildContext context) {
    final unit = size / _frame;
    final eye = _eyeBox * unit;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: glow.clamp(0.0, 1.0),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: _glowBlur * unit, sigmaY: _glowBlur * unit),
                  child: SvgPicture.asset(Illustrations.starDizzyGlow, width: size, height: size),
                ),
              ),
            ),
            Positioned.fill(child: SvgPicture.asset(Illustrations.starDizzyBody, width: size, height: size)),
            for (final c in _eyes)
              Positioned(
                left: (c.dx - _origin) * unit - eye / 2,
                top: (c.dy - _origin) * unit - eye / 2,
                width: eye,
                height: eye,
                child: Transform.rotate(
                  angle: spin,
                  child: SvgPicture.asset(Illustrations.starDizzyEye, width: eye, height: eye),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

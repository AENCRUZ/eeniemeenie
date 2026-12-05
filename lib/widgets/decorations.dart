import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Paths of the illustration assets (exported from the approved design).
abstract final class Illustrations {
  static const String _dir = 'assets/illustrations';
  static const String cloudBand = '$_dir/clouds_bottom_band.svg';
  static const String homeTopClouds = '$_dir/clouds_home_top.svg';
  static const String homeBottomClouds = '$_dir/clouds_home_bottom.svg';
  static const String emptyStateCloud = '$_dir/cloud_empty_state.svg';
  static const String starMascot = '$_dir/star_mascot.svg';
  static const String starMascotSleeping = '$_dir/star_mascot_sleeping.svg';

  // The splash screen's dizzy star, in layers (see DizzyStar).
  static const String starDizzyBody = '$_dir/star_dizzy_body.svg';
  static const String starDizzyGlow = '$_dir/star_dizzy_glow.svg';
  static const String starDizzyEye = '$_dir/star_dizzy_eye.svg';
}

/// Layered clouds at the bottom of every inner screen (yellow, pink, lilac, purple).
class CloudBand extends StatelessWidget {
  const CloudBand({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(
        Illustrations.cloudBand,
        width: double.infinity,
        height: AppDimens.cloudBandHeight,
        fit: BoxFit.fill,
      ),
    );
  }
}

/// A decorative SVG that screen readers skip.
class DecorativeSvg extends StatelessWidget {
  const DecorativeSvg(this.asset, {super.key, this.width, this.height, this.fit = BoxFit.contain});

  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SvgPicture.asset(asset, width: width, height: height, fit: fit),
      );
}

/// The smiling (or sleeping) yellow star mascot.
class StarMascot extends StatelessWidget {
  const StarMascot({super.key, this.size = 62, this.sleeping = false, this.heroTag});

  final double size;
  final bool sleeping;

  /// Set on the splash star and the Home star, so the star flies from one to
  /// the other when the splash hands over to Home (see [Motion.splashFade]).
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final star = DecorativeSvg(
      sleeping ? Illustrations.starMascotSleeping : Illustrations.starMascot,
      width: size,
      height: size,
    );
    return heroTag == null ? star : Hero(tag: heroTag!, child: star);
  }
}

/// The four-point sparkle used as decoration and as the "What stood out" icon.
class Sparkle extends StatelessWidget {
  const Sparkle({super.key, this.size = 24, this.color = AppColors.cloudYellow, this.outline});

  final double size;
  final Color color;

  /// Optional outline colour (the results info boxes use a dark outline).
  final Color? outline;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _SparklePainter(color, outline),
        ),
      );
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.color, this.outline);

  final Color color;
  final Color? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final path = Path()
      ..moveTo(12 * s, 1.5 * s)
      ..cubicTo(13 * s, 8 * s, 16 * s, 11 * s, 22.5 * s, 12 * s)
      ..cubicTo(16 * s, 13 * s, 13 * s, 16 * s, 12 * s, 22.5 * s)
      ..cubicTo(11 * s, 16 * s, 8 * s, 13 * s, 1.5 * s, 12 * s)
      ..cubicTo(8 * s, 11 * s, 11 * s, 8 * s, 12 * s, 1.5 * s)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    if (outline != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = outline!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1 * s
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color || old.outline != outline;
}

/// The History empty-state picture: a sleeping star on a cloud, with sparkles
/// and two "z"s (design/mockups/HistoryEmpty.html, 240 × 190 dp).
class SleepingStarOnCloud extends StatelessWidget {
  const SleepingStarOnCloud({super.key});

  @override
  Widget build(BuildContext context) {
    const zStyle = TextStyle(fontFamily: 'Chango', color: AppColors.cloudLilac);
    return ExcludeSemantics(
      child: SizedBox(
        width: 240,
        height: 190,
        child: Stack(
          children: [
            const Positioned(
              left: 0,
              bottom: 0,
              child: DecorativeSvg(Illustrations.emptyStateCloud, width: 240, height: 150),
            ),
            const Positioned(left: 64, top: 18, child: StarMascot(size: 110, sleeping: true)),
            const Positioned(left: 22, top: 22, child: Sparkle(size: 22, color: AppColors.pink)),
            const Positioned(left: 196, top: 10, child: Sparkle(size: 16, color: AppColors.yellow)),
            Positioned(left: 176, top: 40, child: Text('z', style: zStyle.copyWith(fontSize: 18))),
            Positioned(left: 192, top: 26, child: Text('z', style: zStyle.copyWith(fontSize: 13))),
          ],
        ),
      ),
    );
  }
}

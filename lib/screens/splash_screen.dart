import 'dart:async';

import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/decorations.dart';
import 'home_screen.dart';

/// The static start screen (design/mockups/Splash.html), shown right after the
/// native Android splash. No animation: it continues to Home by itself after
/// [duration], or at once when the user taps anywhere.
///
/// The mockup is a 412 × 917 dp frame. Positions are measured from the centre
/// of the screen (the star sits where the native splash draws it, so the hand-over
/// does not jump), and the whole composition ignores the system text size, because
/// it is a picture, not reading text.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.duration = const Duration(seconds: 2)});

  /// How long the screen stays before continuing to Home.
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _continued = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _continue);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _continue() {
    if (_continued || !mounted) return;
    _continued = true;
    _timer?.cancel();
    // Replaces the splash, so Home becomes the first route. A plain fade (no
    // slide), and no fade at all when the system asks for reduced motion.
    final duration = Motion.of(context, Motion.splashFade);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (_, __, ___) => const HomeShell(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Motion.enter),
          child: child,
        ),
      ),
    );
  }

  // Mockup measurements (dp, 412 × 917 frame; its centre is 206 × 458.5).
  static const double _frameWidth = 412;
  static const double _frameCentreY = 458.5;
  static const double _starSize = 120;
  static const double _starCentreAboveCentre = 98.5; // star centre at y = 360 in the frame
  static const double _gap = 22;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: AppColors.darkPurple,
        body: LayoutBuilder(
          builder: (context, box) {
            final s = box.maxWidth / _frameWidth;
            final centreY = box.maxHeight / 2;
            // A sparkle's top-left, as in the mockup but measured from the screen centre.
            Widget sparkle(double left, double top, double size, Color color) => Positioned(
                  left: left * s,
                  top: centreY + (top - _frameCentreY),
                  child: Sparkle(size: size, color: color),
                );

            return Stack(
              children: [
                sparkle(58, 250, 30, AppColors.pink),
                sparkle(330, 230, 18, AppColors.yellow),
                sparkle(300, 560, 22, AppColors.cloudYellow),
                sparkle(92, 590, 14, AppColors.pink),

                // Star, wordmark and tagline.
                Positioned(
                  top: centreY - _starCentreAboveCentre - _starSize / 2,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      const StarMascot(size: _starSize, heroTag: Motion.mascotHero),
                      const SizedBox(height: _gap),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: FittedBox(fit: BoxFit.scaleDown, child: _Wordmark()),
                      ),
                      const SizedBox(height: _gap),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Your decision-making companion.',
                            style: AppTextStyles.tagline.copyWith(fontSize: 17),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Three colour dots near the bottom.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 90,
                  child: Semantics(
                    label: 'Loading',
                    child: const ExcludeSemantics(child: _Dots()),
                  ),
                ),

                // Tap anywhere to continue.
                Positioned.fill(
                  child: Semantics(
                    button: true,
                    label: 'Continue to Home',
                    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _continue),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// "EenieMeenie" at the splash size (44 px) with the same shadow as the header logo.
class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.logoLarge.copyWith(
      fontSize: 44,
      height: 1,
      shadows: const [Shadow(color: Color(0x73140E28), offset: Offset(0, 3))],
    );
    return Semantics(
      label: 'EenieMeenie',
      header: true,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Eenie', style: base.copyWith(color: AppColors.pink)),
            TextSpan(text: 'Meenie', style: base.copyWith(color: AppColors.logoMeenie)),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots();

  @override
  Widget build(BuildContext context) {
    Widget dot(Color color) => Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [dot(AppColors.pink), dot(AppColors.logoMeenie), dot(AppColors.yellow)],
    );
  }
}

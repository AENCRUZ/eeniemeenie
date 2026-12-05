import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/decorations.dart';
import '../widgets/dizzy_star.dart';
import 'home_screen.dart';
import 'splash_timeline.dart';

/// The start screen (design/mockups/Splash.html), shown right after the native
/// Android splash. The dizzy star pops, sways and spins its eyes, the words rise
/// in, the sparkles twinkle and the dots hop ([SplashPose] has the timings);
/// with reduced motion it is the still mockup. It continues to Home by itself
/// after [duration], or at once when the user taps anywhere.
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

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  Timer? _timer;
  bool _continued = false;
  late final AnimationController _motion = AnimationController(vsync: this, duration: SplashPose.length);
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _continue);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = Motion.reduced(context);
    if (_reduced) {
      _motion.stop();
    } else if (_motion.isDismissed) {
      _motion.forward();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  SplashPose get _pose => _reduced ? SplashPose.still : SplashPose.at(_motion.value * SplashPose.length.inMilliseconds);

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
  static const double _starSize = 140; // glow included; the star itself matches the mockup's 120 box
  static const double _starCentreAboveCentre = 98.5; // star centre at y = 360 in the frame
  static const double _gap = 22;
  static const double _starGap = _gap - (_starSize - 120) / 2; // wordmark stays at the mockup's y

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: AppColors.darkPurple,
        body: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => LayoutBuilder(
            builder: (context, box) {
              final pose = _pose;
              final s = box.maxWidth / _frameWidth;
              final centreY = box.maxHeight / 2;
              // A sparkle's top-left, as in the mockup but measured from the screen centre.
              Widget sparkle(int i, double left, double top, double size, Color color) => Positioned(
                    left: left * s,
                    top: centreY + (top - _frameCentreY),
                    child: Opacity(
                      opacity: pose.sparkles[i].opacity,
                      child: Transform.scale(
                        scale: pose.sparkles[i].scale,
                        child: Sparkle(size: size, color: color),
                      ),
                    ),
                  );
              // Screen readers find the words from the first frame, even while they fade in.
              Widget rising(double opacity, double rise, Widget child) => Opacity(
                    opacity: opacity,
                    alwaysIncludeSemantics: true,
                    child: Transform.translate(offset: Offset(0, rise), child: child),
                  );

              return Stack(
                children: [
                  sparkle(0, 58, 250, 30, AppColors.pink),
                  sparkle(1, 330, 230, 18, AppColors.yellow),
                  sparkle(2, 300, 560, 22, AppColors.cloudYellow),
                  sparkle(3, 92, 590, 14, AppColors.pink),

                  // Star, wordmark and tagline.
                  Positioned(
                    top: centreY - _starCentreAboveCentre - _starSize / 2,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        Hero(
                          tag: Motion.mascotHero,
                          flightShuttleBuilder: _wakeUpShuttle,
                          child: Transform.translate(
                            offset: Offset(0, -pose.starLift),
                            child: Transform.rotate(
                              angle: pose.starTurns * 2 * math.pi,
                              child: Transform.scale(
                                scale: pose.starScale,
                                child: DizzyStar(size: _starSize, spin: pose.eyeSpin, glow: pose.glow),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: _starGap),
                        rising(
                          pose.wordmarkOpacity,
                          pose.wordmarkRise,
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: FittedBox(fit: BoxFit.scaleDown, child: _Wordmark()),
                          ),
                        ),
                        const SizedBox(height: _gap),
                        rising(
                          pose.taglineOpacity,
                          pose.taglineRise,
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
                      child: ExcludeSemantics(child: _Dots(lifts: pose.dotLifts)),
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

/// The splash star waking up on its way to Home: during the hand-over fade the
/// dizzy star cross-fades into Home's smiling star while it flies.
Widget _wakeUpShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final from = (fromHeroContext.widget as Hero).child;
  final to = (toHeroContext.widget as Hero).child;
  final dizzy = direction == HeroFlightDirection.push ? from : to;
  final awake = direction == HeroFlightDirection.push ? to : from;
  final toAwake = CurvedAnimation(parent: animation, curve: Motion.inPlace);
  return Stack(
    fit: StackFit.expand,
    children: [
      FadeTransition(
        opacity: ReverseAnimation(toAwake),
        child: FittedBox(child: dizzy),
      ),
      FadeTransition(opacity: toAwake, child: awake),
    ],
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.lifts});

  /// How far each dot hops up, in dp.
  final List<double> lifts;

  @override
  Widget build(BuildContext context) {
    Widget dot(Color color, double lift) => Transform.translate(
          offset: Offset(0, -lift),
          child: Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        dot(AppColors.pink, lifts[0]),
        dot(AppColors.logoMeenie, lifts[1]),
        dot(AppColors.yellow, lifts[2]),
      ],
    );
  }
}

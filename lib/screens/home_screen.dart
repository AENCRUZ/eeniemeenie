import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../core/motion.dart';
import '../state/nav_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/buttons.dart';
import '../widgets/decorations.dart';
import '../widgets/eenie_logo.dart';
import '../widgets/screen_layout.dart';
import 'flow_navigation.dart';
import 'history_screen.dart';

/// The two top-level tabs: Home and History. The selected tab lives in
/// [NavState], so the Home icon on inner screens can switch back to Home.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final navState = context.watch<NavState>();
    final nav = EenieBottomNav(current: navState.tab, onSelect: navState.select);
    final onHome = navState.tab == NavTab.home;
    // Android Back on the History tab returns to the Home tab; on Home it leaves the app.
    return PopScope(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navState.select(NavTab.home);
      },
      // Tab switch: the new tab fades in over the old one (no slide, the tabs are
      // siblings). The old tab stays fully opaque until it is removed, so the
      // dark backdrop never shows through mid-fade.
      child: AnimatedSwitcher(
        duration: Motion.of(context, Motion.medium),
        switchInCurve: Motion.inPlace,
        switchOutCurve: const Threshold(0.01),
        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
        child: onHome
            ? HomeScreen(key: const ValueKey(NavTab.home), navigationBar: nav)
            : HistoryScreen(key: const ValueKey(NavTab.history), navigationBar: nav),
      ),
    );
  }
}

/// Home (design/mockups/Main.html).
///
/// The mockup is a 412 dp wide frame. Widths scale with the screen, but
/// heights are not fixed: the sky and the top clouds keep their proportions,
/// the hero text sits in the space between them and the bottom clouds, and the
/// page scrolls on very short phones, so nothing can overlap or overflow.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.navigationBar});

  final Widget navigationBar;

  // Mockup measurements (dp, in the 412 dp wide frame).
  static const double _frameWidth = 412;
  static const double _sceneHeight = 318; // sky + cloud edge, above the hero text
  static const double _topCloudTop = 200;
  static const double _topCloudHeight = 150;
  static const double _bottomCloudHeight = 290;
  static const double _bottomCloudHidden = 84; // covered by the nav bar in the mockup

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkPurple,
      bottomNavigationBar: navigationBar,
      body: LayoutBuilder(
        builder: (context, box) {
          final s = box.maxWidth / _frameWidth;
          return CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  children: [
                    _Scene(scale: s, width: box.maxWidth),
                    Expanded(
                      child: ColoredBox(
                        color: AppColors.background,
                        child: Stack(
                          children: [
                            Positioned(left: 334 * s, top: (446 - _sceneHeight) * s, child: Sparkle(size: 46 * s)),
                            Positioned(left: 12 * s, top: (524 - _sceneHeight) * s, child: Sparkle(size: 36 * s)),
                            const Center(child: _Hero()),
                          ],
                        ),
                      ),
                    ),
                    ColoredBox(
                      color: AppColors.background,
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: (_bottomCloudHeight - _bottomCloudHidden) / _bottomCloudHeight,
                          child: DecorativeSvg(
                            Illustrations.homeBottomClouds,
                            width: box.maxWidth,
                            height: _bottomCloudHeight * s,
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Dark sky with the logo, tagline, sparkles, the top cloud edge and the star.
class _Scene extends StatelessWidget {
  const _Scene({required this.scale, required this.width});

  final double scale;
  final double width;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return SizedBox(
      height: HomeScreen._sceneHeight * s,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const Positioned(
            top: 64,
            left: 0,
            right: 0,
            child: Column(
              children: [
                EenieLogo(large: true),
                SizedBox(height: 14),
                Text('Your decision-making companion.', style: AppTextStyles.tagline, textAlign: TextAlign.center),
              ],
            ),
          ),
          Positioned(left: 12 * s, top: 180 * s, child: Sparkle(size: 32 * s, color: AppColors.pink)),
          Positioned(left: 362 * s, top: 166 * s, child: Sparkle(size: 20 * s)),
          Positioned(left: 350 * s, top: 222 * s, child: Sparkle(size: 12 * s, color: AppColors.pink)),
          Positioned(
            left: 0,
            top: HomeScreen._topCloudTop * s,
            width: width,
            height: HomeScreen._topCloudHeight * s,
            child: DecorativeSvg(
              Illustrations.homeTopClouds,
              width: width,
              height: HomeScreen._topCloudHeight * s,
              fit: BoxFit.fill,
            ),
          ),
          Positioned(left: 302 * s, top: 176 * s, child: StarMascot(size: 62 * s, heroTag: Motion.mascotHero)),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: const Text('Too many\nchoices?', style: AppTextStyles.hero, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 10),
          const Text('Let’s figure it out.', style: AppTextStyles.heroSub, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          Text(
            'Compare what matters.\nFind what fits.',
            style: AppTextStyles.body.copyWith(fontSize: 18, height: 1.45),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 26),
          Builder(
            builder: (context) => HeroButton(label: 'Start a new decision', onPressed: () => startNewDecision(context)),
          ),
        ],
      ),
    );
  }
}

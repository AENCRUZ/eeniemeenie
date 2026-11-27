import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'decorations.dart';
import 'eenie_logo.dart';
import 'press_scale.dart';

/// Dark purple header: back arrow, logo, home icon (each 48dp).
class EenieHeader extends StatelessWidget {
  const EenieHeader({super.key, this.onBack, this.onHome});

  /// Null hides the back arrow (top-level screens such as History).
  final VoidCallback? onBack;

  /// Null hides the home icon.
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    const placeholder = SizedBox(
        width: AppDimens.minTouchTarget, height: AppDimens.minTouchTarget);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 18),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              tooltip: 'Back',
              iconSize: 26,
              color: AppColors.white,
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
            )
          else
            placeholder,
          const Expanded(child: Center(child: EenieLogo())),
          if (onHome != null)
            IconButton(
              onPressed: onHome,
              tooltip: 'Home',
              iconSize: 30,
              color: AppColors.white,
              icon: const Icon(Icons.home_outlined),
            )
          else
            placeholder,
        ],
      ),
    );
  }
}

/// The standard EenieMeenie screen: dark header, rounded light body that
/// scrolls, optional cloud band at the bottom, optional bottom navigation.
///
/// [children] are spaced evenly by [gap]. Widgets that belong together (a
/// field and its error, the Next button and its helper line) are single
/// widgets, so the spacing never separates them.
class EenieScreen extends StatelessWidget {
  const EenieScreen({
    super.key,
    required this.children,
    this.onBack,
    this.onHome,
    this.showClouds = true,
    this.bottomNavigationBar,
    this.gap = AppDimens.sectionGap,
    this.scrollController,
  });

  final List<Widget> children;
  final VoidCallback? onBack;
  final VoidCallback? onHome;
  final bool showClouds;
  final Widget? bottomNavigationBar;
  final double gap;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.darkPurple,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            EenieHeader(onBack: onBack, onHome: onHome),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppDimens.bodyTopRadius)),
                child: ColoredBox(
                  color: AppColors.background,
                  child: Stack(
                    children: [
                      if (showClouds)
                        const Positioned(
                            left: 0, right: 0, bottom: 0, child: CloudBand()),
                      Positioned.fill(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          padding: EdgeInsets.fromLTRB(
                            AppDimens.screenPaddingH,
                            AppDimens.screenPaddingTop,
                            AppDimens.screenPaddingH,
                            (showClouds ? AppDimens.cloudBandHeight : 32) +
                                (bottomNavigationBar == null ? bottomInset : 0),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: spaced(children, gap),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Puts a gap of [gap] between widgets.
  static List<Widget> spaced(List<Widget> widgets, double gap) => [
        for (var i = 0; i < widgets.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          widgets[i],
        ],
      ];
}

/// Screen title in Chango, with an optional subtitle in ABeeZee.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(title,
              style: AppTextStyles.screenTitle, textAlign: TextAlign.center),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!,
              style: AppTextStyles.subtitle, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

/// "Step 2 of 3 · Your criteria" with three progress bars.
class StepIndicator extends StatelessWidget {
  const StepIndicator(
      {super.key,
      required this.step,
      required this.label,
      this.totalSteps = 3});

  final int step;
  final int totalSteps;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $step of $totalSteps, $label',
      excludeSemantics: true,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= totalSteps; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == step ? 44 : 28,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < step
                        ? AppColors.purple
                        : i == step
                            ? AppColors.pink
                            : AppColors.lavender,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Step $step of $totalSteps · $label',
              style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

enum NavTab { home, history }

/// Bottom navigation for the two top-level screens (Home, History).
class EenieBottomNav extends StatelessWidget {
  const EenieBottomNav(
      {super.key, required this.current, required this.onSelect});

  final NavTab current;
  final ValueChanged<NavTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkPurple,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppDimens.bottomNavHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                label: 'Home',
                icon: Icons.home_outlined,
                selected: current == NavTab.home,
                onTap: () => onSelect(NavTab.home),
              ),
              _NavItem(
                label: 'History',
                icon: Icons.schedule_rounded,
                selected: current == NavTab.history,
                onTap: () => onSelect(NavTab.history),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.navActive : AppColors.navInactive;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        child: InkResponse(
          onTap: onTap,
          radius: 44,
          child: SizedBox(
            width: 96,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected ? const Color(0x38C95792) : null,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(height: 4),
                Text(label,
                    style: AppTextStyles.caption.copyWith(color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/motion.dart';

/// The app's one page transition: a short horizontal slide combined with a fade.
///
/// - Forward: the new page slides in from the right (a small distance, not the
///   full width) while fading in; the page underneath drifts slightly left.
/// - Back: the same motion in reverse, because it is driven by the route's
///   animation. This also follows the finger during Android's back gesture.
/// - Reduced motion (system "Remove animations"): no slide at all, and the
///   fade is shortened to the first part of the transition.
///
/// It is set once in [AppTheme.light] (`pageTransitionsTheme`), so every
/// `MaterialPageRoute` in the app uses it. Durations and curves are in [Motion].
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  // Offsets are fractions of the screen width.
  static final Tween<Offset> _enter = Tween(begin: const Offset(0.12, 0), end: Offset.zero);
  static final Tween<Offset> _exit = Tween(begin: Offset.zero, end: const Offset(-0.06, 0));

  @override
  Duration get transitionDuration => Motion.pageForward;

  @override
  Duration get reverseTransitionDuration => Motion.pageBack;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = RepaintBoundary(child: child);

    if (Motion.reduced(context)) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: const Interval(0, 0.35)),
        child: page,
      );
    }

    final enter = CurvedAnimation(parent: animation, curve: Motion.enter, reverseCurve: Motion.exit);
    final exit = CurvedAnimation(parent: secondaryAnimation, curve: Motion.enter, reverseCurve: Motion.exit);

    // The page underneath only moves; it is never faded, so the dark background
    // never shows through during the change.
    return SlideTransition(
      position: exit.drive(_exit),
      child: FadeTransition(
        opacity: enter,
        // Own layer for the moving page, so it is not repainted every frame.
        child: SlideTransition(position: enter.drive(_enter), child: page),
      ),
    );
  }
}

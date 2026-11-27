import 'package:flutter/widgets.dart';

/// The app's motion tokens (loosely based on Material 3 motion). All durations
/// and curves used for animation come from here, so nothing is hard-coded on
/// screens and the whole app can be retuned in one place.
abstract final class Motion {
  // Durations.
  static const Duration short = Duration(milliseconds: 100); // press feedback, selection
  static const Duration medium = Duration(milliseconds: 200); // state changes, tab fade
  static const Duration pageForward = Duration(milliseconds: 300);
  static const Duration pageBack = Duration(milliseconds: 260);
  static const Duration splashFade = Duration(milliseconds: 300);
  static const Duration pressRelease = Duration(milliseconds: 160); // spring back after a press
  static const Duration staggerStep = Duration(milliseconds: 40);

  /// Hero tag of the star that flies from the splash to Home.
  static const String mascotHero = 'star-mascot';

  // Curves.
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve inPlace = Curves.easeInOutCubic;

  // Stagger: first items reveal one after another, then the rest together.
  static const int staggerMax = 6;
  static const Duration resultsLeadIn = Duration(milliseconds: 120); // let the page slide in first
  static const double staggerRise = 12; // dp the item travels up

  // Press feedback (buttons, rating circles, nav items).
  static const double pressedScale = 0.96;
  static const Curve spring = Curves.easeOutBack; // slight overshoot on release

  /// True when the system asks for less motion ("Remove animations" on Android).
  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  /// [d], or no time at all when motion is reduced.
  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}

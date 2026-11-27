import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font family names, as declared in pubspec.yaml.
abstract final class AppFonts {
  /// Display font: headings, titles, scores. Use sparingly, never for paragraphs.
  static const String display = 'Chango';

  /// Body font: all readable UI text, labels and buttons.
  static const String body = 'ABeeZee';
}

/// Text styles taken from the approved mockups.
///
/// ABeeZee and Chango each ship in a single weight (400), so no style here
/// uses bold – Flutter would otherwise fake it and blur the letters.
abstract final class AppTextStyles {
  // ── Chango (display) ─────────────────────────────────────────────────────
  static const TextStyle logoSmall = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 28,
    height: 1,
    letterSpacing: 0.5,
  );

  static const TextStyle logoLarge = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 40,
    height: 1,
    letterSpacing: 0.5,
  );

  /// Home hero: "Too many choices?"
  static const TextStyle hero = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 38,
    height: 1.05,
    letterSpacing: 0.5,
    color: AppColors.purple,
  );

  /// Home sub-hero: "Let's figure it out."
  static const TextStyle heroSub = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 25,
    letterSpacing: 0.4,
    color: AppColors.pink,
  );

  /// Screen titles: "What matters most?", "Here's your ranking!"
  static const TextStyle screenTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 22,
    height: 1.25,
    letterSpacing: 0.6,
    color: AppColors.text,
  );

  /// Criterion name on Step 3, top match on the summary.
  static const TextStyle featureName = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 26,
    letterSpacing: 0.5,
    color: AppColors.purple,
  );

  /// Scores such as "78%".
  static const TextStyle score = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 20,
    color: AppColors.text,
  );

  // ── ABeeZee (body) ───────────────────────────────────────────────────────
  static const TextStyle subtitle = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 17,
    height: 1.4,
    color: AppColors.text,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 19,
    color: AppColors.text,
  );

  /// Text inside option pills and fields.
  static const TextStyle input = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 18,
    color: AppColors.text,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    height: 1.5,
    color: AppColors.text,
  );

  /// Text inside info boxes and cards.
  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 14,
    height: 1.45,
    color: AppColors.text,
  );

  /// Helper and error lines (≥13.5px keeps 4.5:1 contrast readable).
  static const TextStyle helper = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 13.5,
    height: 1.4,
    color: AppColors.text,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 13,
    color: AppColors.textMuted,
  );

  static const TextStyle buttonLarge = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 22,
  );

  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 17,
  );

  static const TextStyle tagline = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    letterSpacing: 0.4,
    color: AppColors.yellow,
  );
}

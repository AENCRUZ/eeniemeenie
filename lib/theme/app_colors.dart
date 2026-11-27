import 'package:flutter/material.dart';

/// EenieMeenie colour palette.
///
/// The four brand colours are fixed by the design specification. Every other
/// colour below is a lighter tint (or transparency) of those four, used for
/// surfaces, borders and states, exactly as in the approved mockups.
abstract final class AppColors {
  // ── Official brand colours ───────────────────────────────────────────────
  static const Color darkPurple = Color(0xFF3D365C);
  static const Color purple = Color(0xFF7C4585);
  static const Color pink = Color(0xFFC95792);
  static const Color yellow = Color(0xFFF8B55F);

  // ── Surfaces ─────────────────────────────────────────────────────────────
  /// Main light body behind content (the rounded "card" under the header).
  static const Color background = Color(0xFFFDF8FD);
  static const Color white = Color(0xFFFFFFFF);

  /// Option pills, weight steppers, criterion header card.
  static const Color lavender = Color(0xFFE6D8E9);
  static const Color lavenderBorder = Color(0xFFB48BB8);

  /// Text-field and card outlines.
  static const Color lavenderLine = Color(0xFFD8B9D8);

  /// Info boxes ("Weights add up to 100%", "What stood out").
  static const Color pinkTint = Color(0xFFF7CBE3);
  static const Color pinkTintBorder = Color(0xFFF3B6D6);

  /// Top-ranked result card.
  static const Color pinkCard = Color(0xFFF4A6CF);
  static const Color pinkCardBorder = Color(0xFFE97DB5);

  // ── States ───────────────────────────────────────────────────────────────
  /// Background of a field or card with an error (border uses [pink]).
  static const Color errorTint = Color(0xFFFCEFF6);

  /// Background of "under 100%" and the Adjust & Re-rank banner (border uses [yellow]).
  static const Color warningTint = Color(0xFFFFF4E3);

  /// Disabled icons, disabled "−/+" circles, dashed disabled buttons.
  static const Color disabled = Color(0xFFCDBFD3);
  static const Color disabledSurface = Color(0xFFF4EEF5);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color text = darkPurple;

  /// Secondary text (helper lines, counters, captions). At least 4.5:1 on every
  /// surface it is used on, including the lavender and pink cards
  /// (the earlier #6E6589 was only 3.8–3.9:1 there).
  static const Color textMuted = Color(0xFF5D5478);

  // ── Decorations (clouds) ─────────────────────────────────────────────────
  static const Color cloudLilac = Color(0xFFA86BB0);
  static const Color cloudPink = Color(0xFFE98BBE);
  static const Color cloudYellow = Color(0xFFFCD9A1);

  /// Second half of the "EenieMeenie" wordmark.
  static const Color logoMeenie = cloudLilac;

  // ── Bottom navigation (on [darkPurple]) ──────────────────────────────────
  static const Color navActive = Color(0xFFF29CC8);
  static const Color navInactive = Color(0xFFB7A9D3);

  // ── Rank badges ──────────────────────────────────────────────────────────
  static const Color rank1 = yellow;
  static const Color rank1Border = Color(0xFFD9913A);
  static const Color rank2 = Color(0xFFDCD6C8);
  static const Color rank2Border = Color(0xFFA8A091);
  static const Color rank3 = Color(0xFFB08279);
  static const Color rank3Border = Color(0xFF80574F);

  /// Colours used to tell criteria apart in charts (always shown with a label).
  static const List<Color> criterionColors = [pink, purple, yellow, cloudLilac, cloudPink, rank3];
}

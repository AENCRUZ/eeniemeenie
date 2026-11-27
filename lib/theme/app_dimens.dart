/// Sizes, radii and spacing used across EenieMeenie (from the approved mockups).
abstract final class AppDimens {
  // ── Accessibility ────────────────────────────────────────────────────────
  /// Minimum touch target for any tappable element (Material guideline).
  static const double minTouchTarget = 48;

  // ── Layout ───────────────────────────────────────────────────────────────
  static const double headerHeight = 112;
  static const double bodyTopRadius = 44;
  static const double screenPaddingH = 24;
  static const double screenPaddingTop = 30;
  static const double sectionGap = 18;

  /// Space reserved at the bottom of scrolling screens for the cloud band.
  static const double cloudBandHeight = 130;
  static const double bottomNavHeight = 84;

  // ── Components (minimum heights: they may grow with font scaling) ────────
  static const double fieldMinHeight = 60;
  static const double primaryButtonHeight = 62;
  static const double secondaryButtonHeight = 56;
  static const double heroButtonHeight = 72;
  static const double ratingButtonSize = 48;

  // ── Radii ────────────────────────────────────────────────────────────────
  static const double radiusPill = 999;
  static const double radiusCard = 24;
  static const double radiusField = 20;
  static const double radiusInfo = 22;
  static const double radiusDialog = 32;

  // ── Borders ──────────────────────────────────────────────────────────────
  static const double borderThin = 1.5;
  static const double borderField = 2.5;
  static const double borderStrong = 3;
}

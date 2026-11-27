# EenieMeenie

Flutter **Android** app that helps users compare options using their own
criteria, importance weights and 1–5 ratings. It supports decisions; it never
makes them for the user.

## Design is the source of truth

Every screen must match `design/` exactly: read `design/DESIGN.md` first, then
the images in `design/screens/` and, for exact text, colours and spacing, the
matching HTML in `design/mockups/`. Never invent layouts or wording. If
something is not covered by the design, ask the user instead of guessing.
Data-driven text (scores, "What stood out", helper lines, validation messages)
comes from `lib/logic/`, not hard-coded strings.

## Hard constraints

- **Front-end only.** No backend, no APIs, no cloud, no login, no analytics.
  All logic runs on the device. History uses local storage
  (`shared_preferences`).
- Works fully offline. Fonts and illustrations are bundled assets.
- Portrait only (locked in `main.dart`).
- **Do not change** the rules in `lib/core/app_limits.dart` or the exact
  message strings in `lib/logic/validation.dart` (they come from the approved
  mockups and are covered by tests). If a test fails, fix the code, not these.
- Logic (`lib/models`, `lib/logic`) is pure Dart with no Flutter imports.

## Brand rules

- Colours: `#3D365C` (dark purple), `#7C4585` (purple), `#C95792` (pink),
  `#F8B55F` (yellow), plus lighter tints of these only. Defined in
  `lib/theme/app_colors.dart`; never hard-code other colours.
- Fonts: **Chango** for headings, **ABeeZee** for body text. Bundled in
  `assets/fonts/` (SIL OFL licences included).
- **Never use the `google_fonts` package** (it downloads fonts at runtime).
- Touch targets are at least 48dp.

## Input rules

- 2–6 options; 1–6 criteria.
- Weights move in 5% steps from 5%, and must total exactly 100%.
- Ratings are 1–5, with **none pre-selected**.
- Names are trimmed; duplicates are blocked case-insensitively
  (`lib/logic/name_rules.dart`).

## Scoring

- `points = rating ÷ 5 × weight`; an option's score is the sum over criteria.
- Equal scores share a rank (e.g. 1, 1, 3). Ties keep entry order; see
  `lib/logic/scoring.dart` and its tests for the tie-break details.

## Layout

```
lib/core/     AppLimits
lib/theme/    colours, text styles, dimens, Material theme
lib/models/   Decision, DecisionOption, Criterion (immutable)
lib/logic/    validation, scoring, insights, name rules
lib/widgets/  reusable UI
lib/screens/  Home, Steps 1–3, Results, Details
lib/state/    DecisionFlow, HistoryState, NavState (Provider)
lib/storage/  HistoryStore (shared_preferences)
```

## Commands

```
flutter pub get
flutter analyze     # must report no issues
flutter test        # must pass
dart run flutter_native_splash:create   # after changing splash config
```

## Build plan and status

1. Setup (fonts, colours, theme, AppLimits, splash, portrait lock): **done**
2. Logic and models with unit tests: **done**
3. Reusable widgets, SVG illustrations, temporary widget gallery: **done**
4. Real screens (Home, Steps 1–3, Results, Details) with Provider: **done** (current step finished; not yet checked on a device)
5. History saved locally with `shared_preferences`: **done** (not yet checked on a device)
6. Adjust & Re-rank, Leave dialog + Android Back handling, accessibility pass: **done** (not yet checked on a device)


Step 4 notes (screens were checked against design/ and corrected):
- Results has "Adjust & Re-rank" and "View Decision Details" (see Step 6 notes).
- Back/Home in Steps 1–3 asks "Leave this decision?" when something has been
  entered; Android system Back handling is still step 6.
- `lib/logic/validation.dart`: the Step 3 helper now reads "Rate all N options
  to continue. Nothing is pre-selected." to match mockup 20.
- Layouts must not depend on the 412×917 mockup height. Home flexes with the
  screen and scrolls on short phones. `test/layout/layout_test.dart` pumps
  every main screen at 360×640, 393×852 and 412×915 (plus Home and Step 2 at
  1.3× text) and fails on any overflow; it loads the real fonts first.

Step 5 notes (History):
- A finished decision is saved when Results opens, by decision id, so going
  back and finishing again updates the same entry (never a duplicate).
- Stored as one JSON string per decision under `eeniemeenie.history.v1`.
  Unreadable or invalid entries are skipped silently (debugPrint only).
- History: newest first by `updatedAt`; THIS WEEK = last 7 days, EARLIER = older.
  Tie chip text and the Summary tie card are in `lib/logic/history_text.dart`
  and in `design/DESIGN.md` ("History and Summary rules").
- Summary is view-only for good (Details + Delete). Details from Summary ends
  with "Back to summary". Delete returns to History with a "Decision deleted"
  snackbar.

Step 6 notes:
- Adjust & Re-rank works on a copy (`DecisionFlow.startAdjust/cancelAdjust`);
  the original result and History entry change only when the user finishes.
  Details and the unconfirmed cases are in `design/DESIGN.md` ("Step 6
  implementation notes").
- Back, Home and Android Back on Steps 1–3 go through `leaveFlow` /
  `FlowBackGuard` (`lib/screens/flow_navigation.dart`): Leave dialog, skipped
  when nothing is entered; no dialog in Adjust.
- Accessibility: `test/a11y` checks 48 dp tap targets and labels on every main
  screen; `test/theme/contrast_test.dart` audits text/background colour pairs
  exactly (Flutter's screenshot-based contrast check gives false failures).
  Secondary text is `AppColors.textMuted` #5D5478.

Splash and mascot:
- Start screen: `lib/screens/splash_screen.dart`, built from
  `design/mockups/Splash.html`. Static (no animation), shown after the native
  splash, continues to Home after 2 s or on tap, with no route transition.
  Positions are measured from the screen centre so the star lines up with the
  native splash star.
- The native splash (`flutter_native_splash`) is only the dark background plus
  the star: `assets/splash/splash_mascot.png` is a 640×1280 transparent image
  with the star 98.5 dp above its centre; `splash_mascot_android12.png` is the
  star centred (Android 12+ can only centre an icon). After changing either
  image run `dart run flutter_native_splash:create`.
- The shared mascot is `assets/illustrations/star_mascot.svg` (awake) and
  `star_mascot_sleeping.svg`; both come from one approved design (soft,
  five-point, `#FCD9A1` highlight and eye shines, subtle `#D9913A` rim).

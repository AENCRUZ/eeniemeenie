<div align="center">
  
# ⋆.ೃ࿔.𖥔 ݁ ˖*:･༄ EenieMeenie ⋆.ೃ࿔.𖥔 ݁ ˖*:･༄

<i> <b> A decision-making companion for Android, built with Flutter.
Front-end only: no backend, no accounts, no internet needed. All scoring runs
on the device, and History is saved in local storage. </b> </i>

</div>

## First-time setup

You need the Flutter SDK (stable channel, 3.22 or newer) and an Android device
or emulator.

```bash
# 1. Go into the project folder
cd eeniemeenie

# 2. Generate the Android platform files.
#    This adds the android/ folder and keeps every file that is already here.
flutter create . --project-name eeniemeenie --org com.eeniemeenie --platforms android

# 3. Download the packages listed in pubspec.yaml
flutter pub get

# 4. Generate the native splash screen (dark purple + star mascot; the full start screen is lib/screens/splash_screen.dart)
dart run flutter_native_splash:create

# 5. Check everything
flutter analyze
flutter test

# 6. Run it
flutter run
```

Optional: in `android/app/src/main/AndroidManifest.xml`, add
`android:screenOrientation="portrait"` to the `<activity>` tag. The app
already locks portrait in `main.dart`; this also stops a brief rotation
while the app is starting.

## What step 1 contains

| File | Purpose |
|---|---|
| `pubspec.yaml` | Packages, bundled fonts, splash configuration |
| `assets/fonts/` | Chango and ABeeZee font files plus their OFL licences |
| `assets/splash/` | Native splash star (standard and Android 12 sizes), drawn where the start screen draws it |
| `lib/theme/app_colors.dart` | The four brand colours and their approved tints |
| `lib/theme/app_text_styles.dart` | Chango and ABeeZee text styles from the mockups |
| `lib/theme/app_dimens.dart` | Sizes, radii, 48dp touch targets |
| `lib/theme/app_theme.dart` | Material theme: buttons, text fields, snackbars |
| `lib/core/app_limits.dart` | Input rules (2–6 options, 1–6 criteria, 5% steps…) |
| `lib/widgets/eenie_logo.dart` | The two-colour wordmark |
| `lib/screens/setup_check_screen.dart` | **Temporary** screen to check fonts and colours |
| `test/widget_test.dart` | Starter tests |

## What step 2 adds

Plain Dart, with no Flutter widgets, so it is easy to unit test.

| File | Purpose |
|---|---|
| `lib/models/decision.dart` | The decision: title, options, criteria, weights, ratings. Immutable; every edit returns a copy. Applies the limits (2–6 options, 1–6 criteria, 5–100% weights). Removing an item also removes its ratings. JSON for History. |
| `lib/models/decision_option.dart`, `criterion.dart` | One option; one criterion with its weight |
| `lib/logic/name_rules.dart` | Trimming, and spotting duplicate names regardless of case |
| `lib/logic/validation.dart` | Step 1–3 checks and the exact messages from the mockups |
| `lib/logic/scoring.dart` | Score = Σ(rating ÷ 5 × weight); ranking with shared ranks for ties |
| `lib/logic/insights.dart` | "Strongest on …", "What stood out" and Details highlights |
| `lib/logic/id_generator.dart` | Unique ids without any package |
| `test/…` | Unit tests that use the mockup numbers (78/70/64, the 76/76 tie, 82/66/62) |

Run the tests with `flutter test`.

## What step 3 adds

Reusable widgets in `lib/widgets/`, built from the approved mockups:

| File | Widgets |
|---|---|
| `screen_layout.dart` | `EenieScreen` (header, rounded body, clouds, scrolling), `EenieHeader`, `ScreenTitle`, `StepIndicator`, `EenieBottomNav` |
| `buttons.dart` | `PrimaryButton` (with helper line when disabled), `HeroButton`, `AccentButton`, `OutlinePillButton`, `AddRowButton` (dashed when at the maximum) |
| `inputs.dart` | `EenieTextField` (title / option / criterion looks, pink error state), `RemoveButton`, `ListHeading` (3 / 6 counter), `WeightStepper`, `CriterionRow` |
| `feedback.dart` | `HelperLine`, `FieldErrorText`, `InfoBox`, `TipIcon`, `WeightTotalBox` (under / exactly / over), `ProgressBar`, `StatusNote`, `WhatStoodOutBox`, `AdjustBanner` |
| `rating_widgets.dart` | `RatingCard` (unrated / rated / flagged), `CriterionHeaderCard`, `RatingDots` |
| `result_widgets.dart` | `RankBadge`, `ResultCard`, `StackedBar` |
| `dialogs.dart` | `showLeaveDecisionDialog`, `showDeleteDecisionDialog` |
| `decorations.dart` | `CloudBand`, `StarMascot`, `Sparkle`, `DecorativeSvg` |

Illustrations (clouds, star mascot) are SVG files in `assets/illustrations/`.
The temporary **widget gallery** screen shows every widget, wired to the real
logic, so you can try them on a phone.

## Planned folder structure

```
lib/
  core/        constants and input rules
  theme/       colours, text styles, sizes, Material theme
  models/      Decision, Option, Criterion          (step 2)
  logic/       validation and scoring, pure Dart    (step 2)
  widgets/     reusable UI pieces                   (step 3)
  screens/     one file per screen                  (steps 4–6)
  state/       Provider state for the 3-step flow   (step 4)
  storage/     local History storage                (step 5)
```

## Fonts

Chango and ABeeZee are bundled in `assets/fonts/` under the SIL Open Font
License 1.1. The app does not use the `google_fonts` package, because it
downloads fonts at runtime.

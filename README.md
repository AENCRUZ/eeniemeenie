<div align="center">
  
# ⋆.ೃ࿔.𖥔 ݁ ˖*:･༄ EenieMeenie ⋆.ೃ࿔.𖥔 ݁ ˖*:･༄

<i> <b> A decision-making companion for Android, built with Flutter.
Front-end only: no backend, no accounts, no internet needed. All scoring runs
on the device, and History is saved in local storage. </b> </i>

<br><br>

<img src="docs/screenshots/splash.gif" width="240" alt="EenieMeenie start screen: the dizzy star pops, sways and spins its eyes while the name fades in">

</div>

## About

Too many choices? EenieMeenie helps you compare options using **your own
criteria**, how much each one **matters to you**, and your **1–5 ratings**.
It shows how the options rank and why. It supports the decision; it never
makes it for you.

## Preview

| Home | Step 1: options | Step 2: criteria | Step 3: ratings |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="190" alt="Home screen"> | <img src="docs/screenshots/step1.png" width="190" alt="Step 1, the decision title and three options"> | <img src="docs/screenshots/step2.png" width="190" alt="Step 2, three criteria with weights adding up to 100%"> | <img src="docs/screenshots/step3.png" width="190" alt="Step 3, rating each option for Price"> |

| Results | Decision details | History |
|:---:|:---:|:---:|
| <img src="docs/screenshots/results.png" width="190" alt="Results, Ultrabook 78%, Budget pick 70%, Gaming laptop 64%"> | <img src="docs/screenshots/details.png" width="190" alt="Decision details with priorities and the score breakdown"> | <img src="docs/screenshots/history.png" width="190" alt="History list grouped into This week and Earlier"> |

<sub>Rendered from the app's own screens with the sample "Which laptop to buy?" decision.</sub>

## How it works

1. **Options:** name your decision and add 2–6 options.
2. **Criteria:** add 1–6 things that matter and set how important each one
   is. Weights move in 5% steps and must add up to exactly 100%.
3. **Ratings:** rate every option from 1 to 5 on each criterion. Nothing is
   pre-selected.
4. **Results:** see the ranking, what each option is strongest on, and a
   short "What stood out" summary. **Decision Details** shows the full score
   breakdown.
5. **Adjust & Re-rank:** change weights, criteria or ratings and see the new
   ranking. The original result only changes when you finish.
6. **History:** every finished decision is saved on the phone, newest first,
   grouped into *This week* and *Earlier*. Open one to see its summary or
   delete it.

### How the score works

Each rating is scaled by how important its criterion is:

```
points = rating ÷ 5 × weight
score  = the sum of an option's points (out of 100)
```

Options with equal scores share a rank (for example 1, 1, 3) and keep the
order you entered them in.

## Highlights

- **Private and offline:** no backend, no login, no analytics. Everything,
  History included, stays on the device.
- **Accessible:** touch targets of at least 48 dp, screen reader labels on
  every screen, checked text contrast, and no animation when the phone asks
  for reduced motion.
- **Animated start screen:** the dizzy star mascot, with a matching Android
  launch screen so the hand-over does not jump.
- **Custom app icon:** an adaptive icon on Android 8 and newer.

## Built with

- [Flutter](https://flutter.dev) and Dart, Android only, portrait only
- [provider](https://pub.dev/packages/provider) for the decision flow,
  History and navigation state
- [shared_preferences](https://pub.dev/packages/shared_preferences) for History
- [flutter_svg](https://pub.dev/packages/flutter_svg) for the illustrations
- [intl](https://pub.dev/packages/intl) for dates
- Dev tools: [flutter_native_splash](https://pub.dev/packages/flutter_native_splash),
  [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons),
  [flutter_lints](https://pub.dev/packages/flutter_lints)

## Getting started

You need the Flutter SDK (stable channel, 3.22 or newer) and an Android phone
with USB debugging turned on, or an Android emulator.

```bash
git clone https://github.com/AENCRUZ/eeniemeenie.git
cd eeniemeenie
flutter pub get
flutter run
```

To build an APK you can install on a phone:

```bash
flutter build apk --release
```

The file is saved to `build/app/outputs/flutter-apk/app-release.apk`. It is
signed with Flutter's debug key, which is fine for installing on your own
phones but not for publishing on Google Play.

### Changing the splash or the app icon

The generated Android files are already in the repo. Run these only after
changing the images or their settings in `pubspec.yaml`:

```bash
dart run flutter_native_splash:create   # after changing assets/splash/
dart run flutter_launcher_icons         # after changing assets/icon/
```

## Checks

```bash
flutter analyze   # must report no issues
flutter test      # must pass
```

The tests cover:

- the scoring, validation and insight rules, using the numbers from the
  approved mockups
- every main screen on small, medium and large phones, with typical and
  worst-case data and larger text, failing on any overflow
- 48 dp tap targets, screen reader labels and text contrast
- the splash timings, reduced motion and the hand-over to Home

## Project structure

```
lib/
  core/       input rules (AppLimits) and motion tokens
  theme/      colours, text styles, sizes, Material theme
  models/     Decision, DecisionOption, Criterion (immutable, pure Dart)
  logic/      validation, scoring, insights, name rules (pure Dart)
  widgets/    reusable UI: layout, buttons, inputs, cards, dialogs, mascot
  screens/    Splash, Home, Steps 1–3, Results, Details, History, Summary
  state/      DecisionFlow, HistoryState, NavState (Provider)
  storage/    HistoryStore (shared_preferences)
assets/
  fonts/          Chango and ABeeZee, with their licences
  illustrations/  clouds and star mascots (SVG)
  splash/         native launch screen images
  icon/           app icon source images
design/       approved mockups (images and HTML) and DESIGN.md
docs/         README screenshots
test/         unit, widget, layout and accessibility tests
```

## Design

The approved design in [`design/`](design/) is the source of truth for every
screen: [`design/DESIGN.md`](design/DESIGN.md) lists the screens, exact copy and
behaviour rules; `design/screens/` has the images and `design/mockups/` the
HTML with exact text, colours and spacing.

Brand colours: `#3D365C` dark purple, `#7C4585` purple, `#C95792` pink and
`#F8B55F` yellow, plus lighter tints of these.

## Fonts

Chango (headings) and ABeeZee (body text) are bundled in `assets/fonts/` under
the SIL Open Font License 1.1, so the app works fully offline. The app does
not use the `google_fonts` package, because it downloads fonts at runtime.

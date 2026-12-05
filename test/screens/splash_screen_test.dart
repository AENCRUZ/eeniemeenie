import 'package:eeniemeenie/main.dart';
import 'package:eeniemeenie/screens/splash_screen.dart';
import 'package:eeniemeenie/screens/splash_timeline.dart';
import 'package:eeniemeenie/theme/app_colors.dart';
import 'package:eeniemeenie/widgets/decorations.dart';
import 'package:eeniemeenie/widgets/dizzy_star.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/history_helpers.dart';
import '../helpers/load_fonts.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(loadAppFonts);

  group('Splash screen (design/mockups/Splash.html)', () {
    testWidgets('shows the mockup content on the dark background', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(historyStore: MemoryHistoryStore()));

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('Your decision-making companion.'), findsOneWidget);
      expect(find.bySemanticsLabel('EenieMeenie'), findsOneWidget);
      expect(find.byType(DizzyStar), findsOneWidget);
      expect(find.byType(Sparkle), findsNWidgets(4));
      expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, AppColors.darkPurple);
      // Nothing from Home yet.
      expect(find.text('Start a new decision'), findsNothing);
    });

    testWidgets('continues to Home by itself after 2 seconds, with a short fade', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(historyStore: MemoryHistoryStore()));

      await tester.pump(const Duration(milliseconds: 1900));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      // Fading: Home is already there, the splash is removed once the 300 ms fade ends.
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Start a new decision'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('Start a new decision'), findsOneWidget);
      expect(find.text('Too many\nchoices?'), findsOneWidget);
    });

    testWidgets('the star flies from the splash to Home during the fade', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(historyStore: MemoryHistoryStore()));

      await tester.tapAt(const Offset(40, 700));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Mid-flight: the star is drawn once, above both screens.
      expect(find.byType(StarMascot), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(StarMascot), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tap anywhere continues at once', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(historyStore: MemoryHistoryStore()));

      await tester.tapAt(const Offset(40, 700));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('Start a new decision'), findsOneWidget);
    });

    testWidgets('Home becomes the first route, so leaving a decision still returns to Home', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(historyStore: MemoryHistoryStore()));
      await tester.tapAt(const Offset(40, 700));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start a new decision'));
      await tester.pumpAndSettle();
      expect(find.textContaining('need help deciding on?'), findsOneWidget);

      await tester.binding.handlePopRoute(); // nothing entered: no dialog
      await tester.pumpAndSettle();
      expect(find.text('Start a new decision'), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });

    testWidgets('leaving before the timer fires cancels it (no error)', (tester) async {
      _phone(tester);
      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the words rise in after the star, which is there from the first frame', (tester) async {
      _phone(tester);
      await tester.pumpWidget(const MaterialApp(home: SplashScreen(duration: Duration(minutes: 1))));
      double opacityOf(String text) =>
          tester.widget<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first).opacity;

      expect(find.byType(DizzyStar), findsOneWidget);
      expect(opacityOf('Your decision-making companion.'), 0);
      await tester.pump(const Duration(milliseconds: 600));
      expect(opacityOf('Your decision-making companion.'), 1);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('with reduced motion it is the still mockup', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        const MediaQuery(data: MediaQueryData(disableAnimations: true), child: MaterialApp(home: SplashScreen())),
      );
      final opacity = tester.widget<Opacity>(
        find.ancestor(of: find.text('Your decision-making companion.'), matching: find.byType(Opacity)).first,
      );
      expect(opacity.opacity, 1);
      await tester.pump(const Duration(milliseconds: 500));
      final star = tester.widget<DizzyStar>(find.byType(DizzyStar));
      expect(star.spin, 0);
      expect(star.glow, DizzyStar.restingGlow);
    });

    testWidgets('it ignores the system text size', (tester) async {
      _phone(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      final tagline = tester.getSize(find.text('Your decision-making companion.'));
      tester.platformDispatcher.textScaleFactorTestValue = 1.0;
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      expect(tester.getSize(find.text('Your decision-making companion.')), tagline);
    });
  });

  group('Shared star mascot', () {
    for (final sleeping in [false, true]) {
      for (final size in [32.0, 62.0, 110.0, 120.0]) {
        testWidgets('${sleeping ? 'sleeping' : 'awake'} star renders at $size dp', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                backgroundColor: AppColors.darkPurple,
                body: Center(child: StarMascot(size: size, sleeping: sleeping)),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final rendered = tester.getSize(find.byType(StarMascot));
          expect(rendered.width, closeTo(size, 0.01));
          expect(rendered.height, closeTo(size, 0.01));
        });
      }
    }
  });

  group('Splash animation timings (SplashPose)', () {
    test('starts at rest, where the native splash star is', () {
      final p = SplashPose.at(0);
      expect(p.starScale, 1);
      expect(p.starTurns, 0);
      expect(p.starLift, 0);
      expect(p.glow, closeTo(DizzyStar.restingGlow, 1e-9));
      expect(p.wordmarkOpacity, 0);
      expect(p.taglineOpacity, 0);
    });

    test('pops to 112%, dips to 95%, settles by 470 ms', () {
      expect(SplashPose.at(156).starScale, closeTo(1.12, 1e-9));
      expect(SplashPose.at(312).starScale, closeTo(0.95, 1e-9));
      expect(SplashPose.at(468).starScale, closeTo(1, 1e-9));
    });

    test('sways -8, +7, -6, +4 degrees, then stops at 2 s', () {
      expect(SplashPose.at(780).starTurns * 360, closeTo(-8, 1e-9));
      expect(SplashPose.at(1092).starTurns * 360, closeTo(7, 1e-9));
      expect(SplashPose.at(1404).starTurns * 360, closeTo(-6, 1e-9));
      expect(SplashPose.at(1716).starTurns * 360, closeTo(4, 1e-9));
      expect(SplashPose.at(2100).starTurns, 0);
      expect(SplashPose.at(1248).starLift, closeTo(4, 1e-9));
    });

    test('eyes turn once every 900 ms; words are in by 470 and 570 ms', () {
      expect(SplashPose.at(900).eyeSpin, closeTo(2 * 3.141592653589793, 1e-9));
      expect(SplashPose.at(468).wordmarkOpacity, 1);
      expect(SplashPose.at(572).taglineOpacity, 1);
      expect(SplashPose.at(156).wordmarkRise, 12);
    });

    test('dots hop 6 dp in a wave, 120 ms apart', () {
      final p = SplashPose.at(180);
      expect(p.dotLifts[0], closeTo(6, 1e-9));
      expect(p.dotLifts[1], closeTo(SplashPose.at(60).dotLifts[0], 1e-9));
      expect(SplashPose.at(100).dotLifts[2], 0);
    });
  });
}

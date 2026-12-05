import 'package:eeniemeenie/models/criterion.dart';
import 'package:eeniemeenie/models/decision.dart';
import 'package:eeniemeenie/models/decision_option.dart';
import 'package:eeniemeenie/screens/details_screen.dart';
import 'package:eeniemeenie/screens/history_screen.dart';
import 'package:eeniemeenie/screens/home_screen.dart';
import 'package:eeniemeenie/screens/results_screen.dart';
import 'package:eeniemeenie/screens/step1_screen.dart';
import 'package:eeniemeenie/screens/step2_screen.dart';
import 'package:eeniemeenie/screens/step3_screen.dart';
import 'package:eeniemeenie/screens/splash_screen.dart';
import 'package:eeniemeenie/screens/summary_screen.dart';
import 'package:eeniemeenie/state/decision_flow.dart';
import 'package:eeniemeenie/state/history_state.dart';
import 'package:eeniemeenie/state/nav_state.dart';
import 'package:eeniemeenie/theme/app_theme.dart';
import 'package:eeniemeenie/widgets/dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/history_helpers.dart';
import '../helpers/load_fonts.dart';

/// Accessibility checks on every main screen: tap targets of at least 48 dp and
/// a label for every tappable item (TalkBack). Text contrast is checked exactly
/// in test/theme/contrast_test.dart (Flutter's screenshot-based check gives false
/// failures next to borders).

Decision _laptops() {
  final now = DateTime.now();
  return Decision(
    id: 'a11y',
    title: 'Which laptop to buy?',
    options: const [
      DecisionOption(id: 'b', name: 'Budget pick'),
      DecisionOption(id: 'g', name: 'Gaming laptop'),
      DecisionOption(id: 'u', name: 'Ultrabook'),
    ],
    criteria: const [
      Criterion(id: 'p', name: 'Price', weight: 40),
      Criterion(id: 'f', name: 'Performance', weight: 30),
      Criterion(id: 'd', name: 'Design', weight: 30),
    ],
    ratings: const {
      'p': {'b': 5, 'g': 2, 'u': 3},
      'f': {'b': 2, 'g': 5, 'u': 4},
      'd': {'b': 3, 'g': 3, 'u': 5},
    },
    createdAt: now,
    updatedAt: now,
  );
}

DecisionFlow _finished() {
  final flow = DecisionFlow()
    ..edit((_) => _laptops())
    ..beginRating()
    ..finish();
  return flow;
}

/// Adjust & Re-rank with a new, still unrated criterion (Step 3 banner, "New" tag).
DecisionFlow _adjusting() {
  final flow = _finished()..startAdjust();
  flow
    ..edit((d) => d.decreaseWeight('p').addCriterion().renameCriterion(d.criteria.length.toString(), 'x'))
    ..edit((d) => d.renameCriterion(d.criteria.last.id, 'Battery'))
    ..beginRating();
  return flow;
}

Future<void> _pumpScreen(WidgetTester tester, Widget Function() screen, {required DecisionFlow flow}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final history = HistoryState(MemoryHistoryStore([_laptops()]));
  await history.load();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DecisionFlow>.value(value: flow),
        ChangeNotifierProvider<HistoryState>.value(value: history),
        ChangeNotifierProvider<NavState>(create: (_) => NavState()),
      ],
      child: MaterialApp(theme: AppTheme.light, debugShowCheckedModeBanner: false, home: screen()),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadAppFonts);

  final screens = <String, (Widget Function(), DecisionFlow Function())>{
    // A long timer keeps the splash on screen once its 2.3 s animation settles.
    'Splash': (() => const SplashScreen(duration: Duration(minutes: 1)), _finished),
    'Home': (() => const HomeShell(), _finished),
    'Step 1': (() => const Step1Screen(), _finished),
    'Step 2': (() => const Step2Screen(), _finished),
    'Step 3': (() => const Step3Screen(), _finished),
    'Results': (() => const ResultsScreen(), _finished),
    'Details': (() => const DetailsScreen(), _finished),
    'History': (() => const HistoryScreen(navigationBar: SizedBox.shrink()), _finished),
    'Summary': (() => const SummaryScreen(decisionId: 'a11y'), _finished),
    'Step 2 (adjusting)': (() => const Step2Screen(), _adjusting),
    'Step 3 (adjusting)': (() => const Step3Screen(), _adjusting),
  };

  for (final MapEntry(key: name, value: (build, makeFlow)) in screens.entries) {
    group(name, () {
      testWidgets('tap targets are at least 48 dp', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpScreen(tester, build, flow: makeFlow());
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('every tappable item has a label', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpScreen(tester, build, flow: makeFlow());
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

    });
  }

  testWidgets('Leave and Delete dialogs: targets, labels, contrast', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showLeaveDecisionDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}

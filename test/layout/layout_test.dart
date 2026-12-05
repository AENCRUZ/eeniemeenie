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
import 'package:eeniemeenie/widgets/screen_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/history_helpers.dart';
import '../helpers/load_fonts.dart';

/// Every main screen must lay out without any overflow on small, medium and
/// large phones, with typical and worst-case (6 options, 6 criteria, 25
/// character names) data, and Home and Step 2 also at 1.3x text size.

const _sizes = <String, Size>{
  '360x640': Size(360, 640),
  '393x852': Size(393, 852),
  '412x915': Size(412, 915),
};

Decision _decision({required bool max}) {
  final now = DateTime(2026, 11, 24);
  final optionCount = max ? 6 : 3;
  final weights = max ? [25, 20, 20, 15, 10, 10] : [40, 30, 30];
  final longNames = [
    'Option one with long name',
    'Option two with long name',
    'Option three long name abc',
    'Option four long name abcd',
    'Option five long name abcd',
    'Option six long name abcde',
  ];
  final shortOptions = ['Budget pick', 'Gaming laptop', 'Ultrabook'];
  final shortCriteria = ['Price', 'Performance', 'Design'];
  final longCriteria = [
    'Criterion one long name a',
    'Criterion two long name a',
    'Criterion three long nam',
    'Criterion four long name',
    'Criterion five long name',
    'Criterion six long name',
  ];
  final options = [
    for (var i = 0; i < optionCount; i++) DecisionOption(id: 'o$i', name: max ? longNames[i] : shortOptions[i]),
  ];
  final criteria = [
    for (var i = 0; i < weights.length; i++)
      Criterion(id: 'c$i', name: max ? longCriteria[i] : shortCriteria[i], weight: weights[i]),
  ];
  return Decision(
    id: 'test',
    title: max ? 'A decision title of forty characters!!' : 'Which laptop to buy?',
    options: options,
    criteria: criteria,
    ratings: {
      for (var c = 0; c < criteria.length; c++)
        'c$c': {for (var o = 0; o < optionCount; o++) 'o$o': ((o + c) % 5) + 1},
    },
    createdAt: now,
    updatedAt: now,
  );
}

DecisionFlow _flow({required bool max, String? screen}) {
  final flow = DecisionFlow();
  final d = _decision(max: max);
  flow.edit((_) => d);
  flow.beginRating();
  flow.finish();
  if (screen != null && screen.contains('adjusting')) {
    // Adjust & Re-rank with one new, unrated criterion (banner + "New" tag).
    flow.startAdjust();
    flow.edit((x) => x.decreaseWeight(x.criteria.first.id).addCriterion());
    flow.edit((x) => x.renameCriterion(x.criteria.last.id, 'Battery'));
    flow.beginRating();
  }
  return flow;
}

typedef _Build = Widget Function();

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required DecisionFlow flow,
  required _Build screen,
  double textScale = 1.0,
  bool maxData = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  // History holds one recent decision, one older one and a three-way tie
  // (the longest chip text), all with the same data size as the flow.
  final now = DateTime.now();
  final base = _decision(max: maxData);
  final history = HistoryState(
    MemoryHistoryStore([
      asSaved(base, id: 'recent', updatedAt: now.subtract(const Duration(days: 1))),
      asSaved(tieOf(3), id: 'tie', updatedAt: now.subtract(const Duration(days: 2))),
      asSaved(base, id: 'old', updatedAt: now.subtract(const Duration(days: 30))),
    ]),
  );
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
  // A RenderFlex overflow is reported as a framework exception: fail on it.
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadAppFonts);

  final screens = <String, _Build>{
    // A long timer keeps the splash on screen once its 2.3 s animation settles.
    'Splash': () => const SplashScreen(duration: Duration(minutes: 1)),
    'Home': () => const HomeShell(),
    'History (empty)': () => const _EmptyHistory(),
    'History': () => HistoryScreen(navigationBar: EenieBottomNav(current: NavTab.history, onSelect: (_) {})),
    'Summary': () => const SummaryScreen(decisionId: 'recent'),
    'Summary (tie)': () => const SummaryScreen(decisionId: 'tie'),
    'Step 1': () => const Step1Screen(),
    'Step 2': () => const Step2Screen(),
    'Step 3': () => const Step3Screen(),
    'Results': () => const ResultsScreen(),
    'Details': () => const DetailsScreen(),
    'Step 2 (adjusting)': () => const Step2Screen(),
    'Step 3 (adjusting)': () => const Step3Screen(),
  };

  for (final MapEntry(key: sizeName, value: size) in _sizes.entries) {
    for (final max in [false, true]) {
      for (final MapEntry(key: screenName, value: build) in screens.entries) {
        // Worst-case data already has 6 criteria, so nothing can be added to adjust.
        if (max && screenName.contains('adjusting')) continue;
        testWidgets('$screenName at $sizeName (${max ? 'max data' : 'typical data'}) has no overflow', (tester) async {
          await _pump(tester, size: size, flow: _flow(max: max, screen: screenName), screen: build, maxData: max);
        });
      }
    }

    for (final screenName in screens.keys) {
      for (final max in [false, true]) {
        if (max && screenName.contains('adjusting')) continue;
        testWidgets('$screenName at $sizeName, 1.3x text (${max ? 'max data' : 'typical data'}) has no overflow',
            (tester) async {
          await _pump(tester, size: size, flow: _flow(max: max, screen: screenName), screen: screens[screenName]!, textScale: 1.3, maxData: max);
        });
      }
    }
  }
}

/// The History tab with nothing saved (separate provider set is not needed:
/// an empty store is created here).
class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HistoryState>(
      create: (_) => HistoryState(MemoryHistoryStore()),
      child: HistoryScreen(navigationBar: EenieBottomNav(current: NavTab.history, onSelect: (_) {})),
    );
  }
}

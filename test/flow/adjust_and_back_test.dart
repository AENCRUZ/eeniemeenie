import 'package:eeniemeenie/logic/insights.dart';
import 'package:eeniemeenie/logic/scoring.dart';
import 'package:eeniemeenie/main.dart';
import 'package:eeniemeenie/widgets/inputs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/history_helpers.dart';
import '../helpers/sample_decisions.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// Home → Step 1 → Step 2 → Step 3 → Results for "Which laptop?" with one
/// criterion (Price): Alpha 5 → 100%, Beta 3 → 60%.
Future<void> _finishOneCriterionDecision(WidgetTester tester) async {
  await _tap(tester, find.text('Start a new decision'));
  final fields = find.byType(EenieTextField);
  await tester.enterText(fields.at(0), 'Which laptop?');
  await tester.enterText(fields.at(1), 'Alpha');
  await tester.enterText(fields.at(2), 'Beta');
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Next'));
  await tester.enterText(find.byType(EenieTextField).first, 'Price');
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Next'));
  await _tap(tester, find.bySemanticsLabel('Rate Alpha 5 out of 5'));
  await _tap(tester, find.bySemanticsLabel('Rate Beta 3 out of 5'));
  await _tap(tester, find.text('See results'));
}

void main() {
  group('Adjust & Re-rank', () {
    testWidgets('adding a criterion asks only for its ratings and updates the same History entry', (tester) async {
      _phone(tester);
      final store = MemoryHistoryStore();
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: store));
      await tester.pumpAndSettle();
      await _finishOneCriterionDecision(tester);
      final id = store.items.single.id;

      await _tap(tester, find.text('Adjust & Re-rank'));
      expect(find.text('Adjusting “Which laptop?”'), findsOneWidget);
      expect(
        find.text('Your options, weights and ratings are kept. Leaving now keeps your original result.'),
        findsOneWidget,
      );

      // Price 100% → 95%, new criterion Design takes the 5% left.
      await _tap(tester, find.bySemanticsLabel('Decrease Price weight'));
      await _tap(tester, find.text('Add criterion'));
      await tester.enterText(find.byType(EenieTextField).at(1), 'Design');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Next'));

      // Step 3 only visits the new criterion.
      expect(find.text('1 new criterion to rate'), findsOneWidget);
      expect(find.text('Your earlier ratings for Price are kept.'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Criterion 2 of 2'), findsOneWidget);
      expect(find.text('See results'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Rate Alpha 2 out of 5'));
      await _tap(tester, find.bySemanticsLabel('Rate Beta 5 out of 5'));
      await _tap(tester, find.text('See results'));

      expect(find.text('Here’s your updated ranking!'), findsOneWidget);
      expect(find.text('Updated in your History (no duplicate)'), findsOneWidget);
      expect(find.text('Adding Design helped Beta most: it rated 5 out of 5 there (+5).'), findsOneWidget);
      expect(store.items, hasLength(1));
      expect(store.items.single.id, id);
      expect(store.items.single.criteria, hasLength(2));
    });

    testWidgets('changing only weights goes straight to Results (nothing new to rate)', (tester) async {
      _phone(tester);
      final store = MemoryHistoryStore();
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: store));
      await tester.pumpAndSettle();
      await _finishOneCriterionDecision(tester);

      await _tap(tester, find.text('Adjust & Re-rank'));
      await _tap(tester, find.text('Next'));
      expect(find.text('Here’s your updated ranking!'), findsOneWidget);
      expect(store.items, hasLength(1));
    });

    testWidgets('leaving Adjust keeps the original result and needs no dialog', (tester) async {
      _phone(tester);
      final store = MemoryHistoryStore();
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: store));
      await tester.pumpAndSettle();
      await _finishOneCriterionDecision(tester);

      await _tap(tester, find.text('Adjust & Re-rank'));
      await _tap(tester, find.text('Add criterion'));
      await _tap(tester, find.byTooltip('Back'));

      expect(find.text('Leave this decision?'), findsNothing);
      expect(find.text('Here’s your ranking!'), findsOneWidget);
      expect(find.text('Here’s your updated ranking!'), findsNothing);
      expect(store.items.single.criteria, hasLength(1), reason: 'the original was not touched');

      // Adjusting again starts from the original (one criterion), not the dropped copy.
      await _tap(tester, find.text('Adjust & Re-rank'));
      expect(find.text('1 / 6'), findsOneWidget);
    });

    testWidgets('Android Back in Adjust returns to the original Results', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
      await tester.pumpAndSettle();
      await _finishOneCriterionDecision(tester);

      await _tap(tester, find.text('Adjust & Re-rank'));
      await _systemBack(tester);
      expect(find.text('Here’s your ranking!'), findsOneWidget);
      expect(find.text('Leave this decision?'), findsNothing);
    });
  });

  group('Leave dialog and Android Back on Steps 1–3', () {
    testWidgets('Step 1 with nothing entered: Back leaves without a dialog', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Start a new decision'));

      await _systemBack(tester);
      expect(find.text('Leave this decision?'), findsNothing);
      expect(find.text('Too many\nchoices?'), findsOneWidget);
    });

    testWidgets('Step 1 with something entered: Android Back asks, Keep editing stays', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Start a new decision'));
      await tester.enterText(find.byType(EenieTextField).first, 'Something');
      await tester.pumpAndSettle();

      await _systemBack(tester);
      expect(find.text('Leave this decision?'), findsOneWidget);
      await _tap(tester, find.text('Keep editing'));
      expect(find.text('Leave this decision?'), findsNothing);
      expect(find.textContaining('need help deciding on?'), findsOneWidget);

      await _systemBack(tester);
      await _tap(tester, find.text('Leave without saving'));
      expect(find.text('Too many\nchoices?'), findsOneWidget);
    });

    testWidgets('Step 2: header Back, Home icon and Android Back all ask', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Start a new decision'));
      final fields = find.byType(EenieTextField);
      await tester.enterText(fields.at(0), 'Which laptop?');
      await tester.enterText(fields.at(1), 'Alpha');
      await tester.enterText(fields.at(2), 'Beta');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Next'));
      expect(find.text('What matters most?'), findsOneWidget);

      for (final action in [
        () => tester.tap(find.byTooltip('Back')),
        () => tester.tap(find.byTooltip('Home')),
        () => tester.binding.handlePopRoute(),
      ]) {
        await action();
        await tester.pumpAndSettle();
        expect(find.text('Leave this decision?'), findsOneWidget);
        await _tap(tester, find.text('Keep editing'));
        expect(find.text('What matters most?'), findsOneWidget);
      }
    });

    testWidgets('Android Back on the History tab returns to the Home tab', (tester) async {
      _phone(tester);
      await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('History'));
      expect(find.text('Your decisions'), findsOneWidget);

      await _systemBack(tester);
      expect(find.text('Too many\nchoices?'), findsOneWidget);
    });
  });

  group('Insights.adjustedSummary', () {
    test('matches the design example (Battery added, Price lowered)', () {
      final before = Scoring.rank(mainExample());
      final after = Scoring.rank(adjustedExample());
      expect(
        Insights.adjustedSummary(before, after),
        'Adding Battery helped Ultrabook most: it rated 5 out of 5 there (+20). '
        'With Price at 30%, Budget pick’s lead on Price counts for less.',
      );
    });

    test('is null when no criterion was added (the normal summary is used)', () {
      final before = Scoring.rank(mainExample());
      final weightsOnly = Scoring.rank(tieExample());
      expect(Insights.adjustedSummary(before, weightsOnly), isNull);
    });
  });
}

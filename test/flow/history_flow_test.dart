import 'package:eeniemeenie/logic/history_text.dart';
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

void main() {
  testWidgets('finishing a decision saves it; going back and finishing again updates the same entry', (tester) async {
    _phone(tester);
    final store = MemoryHistoryStore();
    await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: store));
    await tester.pumpAndSettle();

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

    expect(find.text('Saved to your History'), findsOneWidget);
    expect(store.items, hasLength(1));
    final id = store.items.single.id;

    // Back to Step 2 (data kept), then to Results again.
    await _tap(tester, find.text('Adjust & Re-rank'));
    expect(find.text('What matters most?'), findsOneWidget);
    await _tap(tester, find.text('Next')); // nothing new to rate: straight to Results
    expect(find.text('Here’s your updated ranking!'), findsOneWidget);
    expect(find.text('Updated in your History (no duplicate)'), findsOneWidget);

    expect(store.items, hasLength(1), reason: 'the same History entry is updated, not duplicated');
    expect(store.items.single.id, id);
    expect(store.items.single.ratings.values.single.values, containsAll([5, 3]));

    // A second, separate decision is a second entry.
    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('History'));
    expect(find.text('Top match: Alpha · 100%'), findsOneWidget);
    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('EARLIER'), findsNothing);
  });

  testWidgets('History list, Summary, Details return label and Delete', (tester) async {
    _phone(tester);
    final now = DateTime.now();
    final recent = asSaved(mainExample(), id: 'recent', updatedAt: now.subtract(const Duration(days: 1)));
    final old = asSaved(tieExample(), id: 'old', updatedAt: now.subtract(const Duration(days: 20)));
    final store = MemoryHistoryStore([old, recent]);

    await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: store));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('History'));

    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('EARLIER'), findsOneWidget);
    expect(find.text('Top match: Ultrabook · 78%'), findsOneWidget);
    expect(find.text('Tie: Budget pick & Ultrabook · 76%'), findsOneWidget);
    // Newest first: the recent card is above the older one.
    expect(
      tester.getTopLeft(find.text('Top match: Ultrabook · 78%')).dy,
      lessThan(tester.getTopLeft(find.text('Tie: Budget pick & Ultrabook · 76%')).dy),
    );

    // Summary of the tied decision.
    await _tap(tester, find.text('Tie: Budget pick & Ultrabook · 76%'));
    expect(find.text('Top match (tie)'), findsOneWidget);
    expect(find.text('Budget pick and Ultrabook'), findsOneWidget);
    expect(find.text(HistoryText.decidedOn(old)), findsOneWidget);
    // View-only: no Adjust & Re-rank here.
    expect(find.text('Adjust & Re-rank'), findsNothing);

    // Details from Summary returns to Summary.
    await _tap(tester, find.text('View Decision Details'));
    expect(find.text('Decision details'), findsOneWidget);
    expect(find.text('Back to results'), findsNothing);
    await _tap(tester, find.text('Back to summary'));
    expect(find.text('Top match (tie)'), findsOneWidget);

    // Delete: confirm, return to History, snackbar, entry gone.
    await _tap(tester, find.text('Delete this decision'));
    expect(find.text('Delete this decision?'), findsOneWidget);
    await _tap(tester, find.text('Keep it'));
    expect(store.items, hasLength(2));

    await _tap(tester, find.text('Delete this decision'));
    await _tap(tester, find.text('Delete'));
    expect(find.text('Decision deleted'), findsOneWidget);
    expect(store.items.map((d) => d.id), ['recent']);
    expect(find.text('Your decisions'), findsOneWidget);
    expect(find.text('Tie: Budget pick & Ultrabook · 76%'), findsNothing);
    expect(find.text('EARLIER'), findsNothing);

    // Deleting the last one shows the empty state.
    await _tap(tester, find.text('Top match: Ultrabook · 78%'));
    await _tap(tester, find.text('Delete this decision'));
    await _tap(tester, find.text('Delete'));
    expect(find.text('No decisions yet'), findsOneWidget);
  });

  testWidgets('History with nothing readable shows the empty state', (tester) async {
    _phone(tester);
    await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('History'));
    expect(find.text('No decisions yet'), findsOneWidget);
  });
}

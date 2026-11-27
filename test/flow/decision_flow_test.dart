import 'package:eeniemeenie/main.dart';
import '../helpers/history_helpers.dart';
import 'package:eeniemeenie/widgets/inputs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Walks the whole flow: Home → Step 1 → Step 2 → Step 3 → Results → Details.
void main() {
  testWidgets('full flow produces a ranking', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
    expect(find.text('Let’s figure it out.'), findsOneWidget);
    expect(find.text('Your decision-making companion.'), findsOneWidget);
    await tester.tap(find.text('Start a new decision'));
    await tester.pumpAndSettle();

    // Step 1: title and helper text come from the design.
    expect(find.textContaining('need help deciding on?'), findsOneWidget);
    expect(find.text('Name your decision and at least 2 options to continue.'), findsOneWidget);
    final fields = find.byType(EenieTextField);
    await tester.enterText(fields.at(0), 'Which laptop?');
    await tester.enterText(fields.at(1), 'Alpha');
    await tester.enterText(fields.at(2), 'Beta');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 2: one criterion already holds 100%.
    await tester.enterText(find.byType(EenieTextField).first, 'Price');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 3: no rating is preselected, so See results is disabled.
    expect(find.text('See results'), findsOneWidget);
    expect(find.text('Rate all 2 options to continue. Nothing is pre-selected.'), findsOneWidget);
    expect(
      find.textContaining('Higher means a better fit for you. For costs like price, cheaper earns a higher rating.'),
      findsOneWidget,
    );
    Future<void> rate(String option, int value) async {
      final f = find.bySemanticsLabel('Rate $option $value out of 5');
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await rate('Alpha', 5);
    expect(find.text('Rate Beta to continue.'), findsOneWidget);
    await rate('Beta', 3);

    await tester.ensureVisible(find.text('See results'));
    await tester.tap(find.text('See results'));
    await tester.pumpAndSettle();

    // Single criterion at 100%: 5 → 100%, 3 → 60%.
    expect(find.text('Here’s your ranking!'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);

    await tester.ensureVisible(find.text('View Decision Details'));
    await tester.tap(find.text('View Decision Details'));
    await tester.pumpAndSettle();
    expect(find.text('Decision details'), findsOneWidget);
    expect(find.text('points = rating ÷ 5 × weight'), findsOneWidget);
    expect(find.text('Score breakdown'), findsOneWidget);
    await tester.ensureVisible(find.text('Back to results'));
    await tester.tap(find.text('Back to results'));
    await tester.pumpAndSettle();

    // Adjust & Re-rank goes back to Step 2 with the data kept.
    expect(find.text('Adjust & Re-rank'), findsOneWidget);
    await tester.tap(find.text('Adjust & Re-rank'));
    await tester.pumpAndSettle();
    expect(find.text('What matters most?'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
  });

  testWidgets('History tab shows the empty state and can start a decision', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(EenieMeenieApp(showSplash: false, historyStore: MemoryHistoryStore()));
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Your decisions'), findsOneWidget);
    expect(find.text('No decisions yet'), findsOneWidget);
    expect(find.text('When you finish a decision, it’ll be saved here so you can look back anytime.'), findsOneWidget);
    await tester.tap(find.text('Start a new decision'));
    await tester.pumpAndSettle();
    expect(find.textContaining('need help deciding on?'), findsOneWidget);
  });
}

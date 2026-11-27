import 'package:eeniemeenie/logic/history_text.dart';
import 'package:eeniemeenie/logic/scoring.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/history_helpers.dart';
import '../helpers/sample_decisions.dart';

void main() {
  group('top-match chip', () {
    test('a single winner', () {
      expect(HistoryText.topMatchChip(Scoring.rank(mainExample())), 'Top match: Ultrabook · 78%');
    });

    test('two tied: both names with & in the order entered', () {
      // Budget pick is entered before Ultrabook, both 76%.
      expect(HistoryText.topMatchChip(Scoring.rank(tieExample())), 'Tie: Budget pick & Ultrabook · 76%');
    });

    test('three or more tied: the number of options', () {
      expect(HistoryText.topMatchChip(Scoring.rank(tieOf(3))), 'Tie: 3 options · 80%');
      expect(HistoryText.topMatchChip(Scoring.rank(tieOf(6))), 'Tie: 6 options · 80%');
    });
  });

  group('Summary card', () {
    test('label and names without a tie', () {
      final r = Scoring.rank(mainExample());
      expect(HistoryText.summaryCardLabel(r), 'Top match');
      expect(HistoryText.summaryCardNames(r), 'Ultrabook');
    });

    test('label and names on a tie', () {
      final two = Scoring.rank(tieExample());
      expect(HistoryText.summaryCardLabel(two), 'Top match (tie)');
      expect(HistoryText.summaryCardNames(two), 'Budget pick and Ultrabook');
      expect(HistoryText.summaryCardNames(Scoring.rank(tieOf(3))), 'Alpha, Beta and Gamma');
    });
  });

  group('dates', () {
    test('card subtitle and "Decided on" use updatedAt', () {
      final d = asSaved(mainExample(), updatedAt: DateTime(2026, 11, 24, 9));
      expect(HistoryText.cardSubtitle(d), 'Nov 24 · 3 options');
      expect(HistoryText.decidedOn(d), 'Decided on Nov 24, 2026');
    });
  });

  group('grouping by week', () {
    final now = DateTime(2026, 11, 24, 12);
    DateTime ago(int days, {int hours = 0}) => now.subtract(Duration(days: days, hours: hours));

    ({List<String> thisWeek, List<String> earlier}) group(Map<String, DateTime> items) {
      final g = HistoryText.groupByWeek(items.entries, (e) => e.value, now);
      return (thisWeek: [for (final e in g.thisWeek) e.key], earlier: [for (final e in g.earlier) e.key]);
    }

    test('last 7 days is THIS WEEK, older is EARLIER', () {
      final g = group({
        'today': now,
        'three days': ago(3),
        'six days': ago(6, hours: 23),
        'eight days': ago(8),
        'a month': ago(30),
      });
      expect(g.thisWeek, ['today', 'three days', 'six days']);
      expect(g.earlier, ['eight days', 'a month']);
    });

    test('exactly 7 days ago is EARLIER', () {
      final g = group({'seven': ago(7), 'six': ago(6)});
      expect(g.thisWeek, ['six']);
      expect(g.earlier, ['seven']);
    });

    test('each group is newest first, whatever the input order', () {
      final g = group({'b': ago(5), 'c': ago(1), 'a': ago(40), 'd': ago(20)});
      expect(g.thisWeek, ['c', 'b']);
      expect(g.earlier, ['d', 'a']);
    });

    test('empty groups are empty', () {
      final g = group({'only': ago(1)});
      expect(g.earlier, isEmpty);
    });
  });
}

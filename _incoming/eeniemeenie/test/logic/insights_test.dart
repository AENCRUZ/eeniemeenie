import 'package:flutter_test/flutter_test.dart';

import 'package:eeniemeenie/logic/insights.dart';
import 'package:eeniemeenie/logic/scoring.dart';

import '../helpers/sample_decisions.dart';

void main() {
  group('Card reasons', () {
    test('match the Results mockup', () {
      final r = Scoring.rank(mainExample());
      expect(Insights.cardReason(r.scoreFor('u')), 'Strongest on Design (+30)');
      expect(Insights.cardReason(r.scoreFor('b')), 'Strongest on Price (+40)');
      expect(Insights.cardReason(r.scoreFor('g')), 'Strongest on Performance (+30)');
    });

    test('match the updated-results mockup after Adjust & Re-rank', () {
      final r = Scoring.rank(adjustedExample());
      expect(Insights.cardReason(r.scoreFor('u')), 'Strongest on Performance (+24)');
      expect(Insights.cardReason(r.scoreFor('b')), 'Strongest on Price (+30)');
    });
  });

  group('What stood out (Results)', () {
    test('main example names the winner and the top-priority leader', () {
      final text = Insights.resultsSummary(Scoring.rank(mainExample()));
      expect(
        text,
        'Ultrabook came first because it scored well on all three criteria. '
        'Budget pick led on Price, your top priority, but fell behind on Performance.',
      );
    });

    test('tie example names what each tied option wins on', () {
      final text = Insights.resultsSummary(Scoring.rank(tieExample()));
      expect(
        text,
        'It’s a tie at 76%! Budget pick wins on Price, Ultrabook on Design. '
        'Try fine-tuning your weights, or trust your gut. You know best.',
      );
    });

    test('never tells the user what to choose', () {
      for (final d in [mainExample(), tieExample(), adjustedExample()]) {
        final text = Insights.resultsSummary(Scoring.rank(d)).toLowerCase();
        expect(text, isNot(contains('you should')));
        expect(text, isNot(contains('best choice')));
      }
      expect(Insights.disclaimer, contains('The final choice is always yours.'));
    });
  });

  test('Details highlights give one line per option, in rank order', () {
    final lines = Insights.detailsHighlights(Scoring.rank(mainExample()));
    expect(lines, [
      'Ultrabook came out on top thanks to Design (+30).',
      'Budget pick earned the most from Price, your biggest priority.',
      'Gaming laptop earned the most from Performance (+30).',
    ]);
  });

  group('Helpers', () {
    test('formatPoints drops needless decimals', () {
      expect(Insights.formatPoints(30), '30');
      expect(Insights.formatPoints(12.5), '12.5');
    });

    test('joinNames reads naturally', () {
      expect(Insights.joinNames(['A']), 'A');
      expect(Insights.joinNames(['A', 'B']), 'A and B');
      expect(Insights.joinNames(['A', 'B', 'C']), 'A, B and C');
    });
  });
}

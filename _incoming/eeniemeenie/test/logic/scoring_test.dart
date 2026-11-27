import 'package:flutter_test/flutter_test.dart';

import 'package:eeniemeenie/logic/scoring.dart';

import '../helpers/sample_decisions.dart';

List<String> namesInOrder(RankingResult r) => [for (final s in r.ranked) s.option.name];
List<int> scoresInOrder(RankingResult r) => [for (final s in r.ranked) s.displayScore];
List<int> ranksInOrder(RankingResult r) => [for (final s in r.ranked) s.rank];

void main() {
  group('Main example (weights 40 / 30 / 30)', () {
    final result = Scoring.rank(mainExample());

    test('ranks Ultrabook 78, Budget pick 70, Gaming laptop 64', () {
      expect(namesInOrder(result), ['Ultrabook', 'Budget pick', 'Gaming laptop']);
      expect(scoresInOrder(result), [78, 70, 64]);
      expect(ranksInOrder(result), [1, 2, 3]);
      expect(result.isTopTie, isFalse);
    });

    test('points per criterion match the Decision Details screen', () {
      final ultrabook = result.scoreFor('u');
      expect([for (final c in ultrabook.contributions) c.points], [24, 24, 30]);
      final budget = result.scoreFor('b');
      expect([for (final c in budget.contributions) c.points], [40, 12, 18]);
      final gaming = result.scoreFor('g');
      expect([for (final c in gaming.contributions) c.points], [16, 30, 18]);
    });

    test('scores are exact whole numbers with 5% weight steps', () {
      for (final s in result.ranked) {
        expect(s.score, s.score.roundToDouble());
      }
    });

    test('strongest criterion per option', () {
      expect(result.scoreFor('u').strongest.criterion.name, 'Design');
      expect(result.scoreFor('b').strongest.criterion.name, 'Price');
      expect(result.scoreFor('g').strongest.criterion.name, 'Performance');
    });

    test('top priority is the criterion with the highest weight', () {
      expect(result.topPriority.name, 'Price');
    });
  });

  group('Tie example (weights 50 / 20 / 30)', () {
    final result = Scoring.rank(tieExample());

    test('two options share first place and the next rank is 3', () {
      expect(scoresInOrder(result), [76, 76, 58]);
      expect(ranksInOrder(result), [1, 1, 3]);
      expect(result.isTopTie, isTrue);
      expect(result.winners.length, 2);
      expect(result.ranked[0].isTied && result.ranked[1].isTied, isTrue);
      expect(result.ranked[2].isTied, isFalse);
    });

    test('tied options keep the order the user entered them', () {
      // Budget pick was entered before Ultrabook.
      expect(namesInOrder(result).take(2).toList(), ['Budget pick', 'Ultrabook']);
    });

    test('equal points are broken by the higher rating', () {
      // Ultrabook: Price 3×50 = 150, Design 5×30 = 150 → Design (rated 5).
      expect(result.scoreFor('u').strongest.criterion.name, 'Design');
    });
  });

  group('Adjusted example (Battery added, 30 / 30 / 20 / 20)', () {
    final result = Scoring.rank(adjustedExample());

    test('ranks Ultrabook 82, Budget pick 66, Gaming laptop 62', () {
      expect(namesInOrder(result), ['Ultrabook', 'Budget pick', 'Gaming laptop']);
      expect(scoresInOrder(result), [82, 66, 62]);
    });

    test('Ultrabook is now strongest on Performance (+24)', () {
      final strongest = result.scoreFor('u').strongest;
      expect(strongest.criterion.name, 'Performance');
      expect(strongest.points, 24);
    });
  });

  test('ranking an incompletely rated decision throws', () {
    final unrated = laptopDecision({'price': 40, 'perf': 30, 'design': 30}, rated: false);
    expect(() => Scoring.rank(unrated), throwsArgumentError);
  });

  test('a perfect 5 on every criterion scores 100', () {
    var d = laptopDecision({'price': 40, 'perf': 30, 'design': 30}, rated: false);
    for (final c in d.criteria) {
      for (final o in d.options) {
        d = d.setRating(c.id, o.id, 5);
      }
    }
    expect(Scoring.rank(d).ranked.first.score, 100);
    expect(ranksInOrder(Scoring.rank(d)), [1, 1, 1]);
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:eeniemeenie/core/app_limits.dart';
import 'package:eeniemeenie/models/decision.dart';

import '../helpers/sample_decisions.dart';

void main() {
  group('Blank decision (Step 1 starting state)', () {
    final d = Decision.blank();

    test('has an empty title, 2 empty options and 1 criterion at 100%', () {
      expect(d.title, '');
      expect(d.options.length, 2);
      expect(d.options.every((o) => o.name.isEmpty), isTrue);
      expect(d.criteria.single.weight, 100);
    });

    test('remove is disabled at the minimum of 2 options', () {
      expect(d.canRemoveOption, isFalse);
      expect(() => d.removeOption(d.options.first.id), throwsStateError);
    });

    test('every new id is unique', () {
      final ids = {d.id, for (final o in d.options) o.id, for (final c in d.criteria) c.id};
      expect(ids.length, 4);
    });
  });

  group('Option limits', () {
    test('add is disabled at the maximum of 6 options', () {
      var d = Decision.blank();
      while (d.canAddOption) {
        d = d.addOption();
      }
      expect(d.options.length, AppLimits.maxOptions);
      expect(() => d.addOption(), throwsStateError);
    });

    test('removing an option also removes its ratings', () {
      final d = mainExample().removeOption('g');
      expect(d.options.map((o) => o.id).toList(), ['b', 'u']);
      for (final c in d.criteria) {
        expect(d.ratings[c.id]!.containsKey('g'), isFalse);
      }
      expect(d.isFullyRated, isTrue);
    });
  });

  group('Criteria and weights', () {
    test('a new criterion takes whatever is left of 100%', () {
      final d = laptopDecision({'price': 40, 'perf': 30}).addCriterion();
      expect(d.criteria.last.weight, 30);
      expect(d.weightTotal, 100);
    });

    test('a new criterion starts at 5% when nothing is left', () {
      final d = mainExample().addCriterion();
      expect(d.criteria.last.weight, 5);
      expect(d.weightTotal, 105);
    });

    test('weights move in 5% steps between 5% and 100%', () {
      var d = laptopDecision({'price': 40, 'perf': 35, 'design': 5});
      expect(d.canDecreaseWeight('design'), isFalse, reason: 'minus is disabled at 5%');
      expect(() => d.decreaseWeight('design'), throwsStateError);
      d = d.increaseWeight('design');
      expect(d.criterionById('design').weight, 10);
    });

    test('the last remaining criterion automatically gets 100%', () {
      final d = mainExample().removeCriterion('perf').removeCriterion('design');
      expect(d.criteria.single.weight, 100);
      expect(d.canRemoveCriterion, isFalse);
      expect(d.canIncreaseWeight('price'), isFalse, reason: 'plus is disabled at 100%');
    });

    test('removing a criterion also removes its ratings', () {
      final d = mainExample().removeCriterion('design');
      expect(d.ratings.containsKey('design'), isFalse);
    });
  });

  group('Ratings and Adjust & Re-rank', () {
    test('ratings outside 1–5 are rejected', () {
      expect(() => mainExample().setRating('price', 'b', 0), throwsArgumentError);
      expect(() => mainExample().setRating('price', 'b', 6), throwsArgumentError);
    });

    test('adding a criterion keeps every earlier rating and asks only for the new one', () {
      final original = mainExample();
      var adjusted = original.addCriterion();
      final newId = adjusted.criteria.last.id;
      adjusted = adjusted.renameCriterion(newId, 'Battery');

      expect(adjusted.criteriaNeedingRatings.map((c) => c.id).toList(), [newId]);
      for (final c in original.criteria) {
        expect(adjusted.ratings[c.id], original.ratings[c.id]);
      }
    });

    test('editing a copy never changes the saved original', () {
      final original = mainExample();
      original.increaseWeight('price').setRating('price', 'b', 1);
      expect(original.criterionById('price').weight, 40);
      expect(original.ratingFor('price', 'b'), 5);
    });

    test('adding an option asks for its ratings on every criterion', () {
      final d = mainExample().addOption();
      expect(d.criteriaNeedingRatings.length, 3);
    });
  });

  group('Saving', () {
    test('cleaned() trims every name', () {
      final d = mainExample().withTitle('  Which   laptop? ').renameOption('b', ' Budget  pick ').cleaned();
      expect(d.title, 'Which laptop?');
      expect(d.optionById('b').name, 'Budget pick');
    });

    test('JSON round trip keeps everything', () {
      final original = mainExample();
      final restored = Decision.fromJson(
        Map<String, Object?>.from(jsonDecode(jsonEncode(original.toJson())) as Map),
      );
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.options, original.options);
      expect(restored.criteria, original.criteria);
      expect(restored.ratings, original.ratings);
      expect(restored.createdAt, original.createdAt);
    });
  });
}

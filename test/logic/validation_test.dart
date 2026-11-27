import 'package:flutter_test/flutter_test.dart';

import 'package:eeniemeenie/logic/name_rules.dart';
import 'package:eeniemeenie/logic/validation.dart';
import 'package:eeniemeenie/models/decision.dart';

import '../helpers/sample_decisions.dart';

void main() {
  group('NameRules', () {
    test('clean trims and collapses spaces', () {
      expect(NameRules.clean('  Budget   pick '), 'Budget pick');
    });

    test('duplicate key ignores case and extra spaces', () {
      expect(NameRules.duplicateKey(' BUDGET  pick'), NameRules.duplicateKey('Budget pick'));
    });
  });

  group('Step 1 – decision and options', () {
    test('starting state: Next disabled with the starting helper text', () {
      final v = Step1Validation.of(Decision.blank());
      expect(v.canContinue, isFalse);
      expect(v.isUntouched, isTrue);
      expect(v.helperMessage, 'Name your decision and at least 2 options to continue.');
    });

    test('ready state: no issues, Next enabled', () {
      final v = Step1Validation.of(mainExample());
      expect(v.canContinue, isTrue);
      expect(v.helperMessage, isNull);
    });

    test('mockup 12: blank title, blank option and duplicate option', () {
      var d = mainExample().withTitle('   ');
      d = d.renameOption('g', '');
      d = d.renameOption('u', 'budget pick');
      final v = Step1Validation.of(d);

      expect(v.titleIssue?.message, 'Give your decision a name.');
      expect(v.optionIssues['g']?.message, 'Give this option a name, or remove it.');
      expect(v.optionIssues['u']?.error, NameError.duplicate);
      expect(v.optionIssues['u']?.message, '“Budget pick” is already on your list.');
      expect(v.optionIssues.containsKey('b'), isFalse, reason: 'the first occurrence is fine');
      expect(v.helperMessage, 'Fix 3 fields to continue.');
    });

    test('over-long names are flagged', () {
      final d = mainExample().renameOption('b', 'x' * 26);
      expect(Step1Validation.of(d).optionIssues['b']?.error, NameError.tooLong);
    });
  });

  group('Step 2 – criteria and weights', () {
    test('exactly 100%: ready', () {
      final v = Step2Validation.of(mainExample());
      expect(v.weightStatus, WeightStatus.exact);
      expect(v.canContinue, isTrue);
      expect(v.totalMessage, startsWith('Weights add up to 100%.'));
    });

    test('mockup 18: under 100% (40 + 35 + 5 = 80)', () {
      final v = Step2Validation.of(laptopDecision({'price': 40, 'perf': 35, 'design': 5}));
      expect(v.total, 80);
      expect(v.weightStatus, WeightStatus.under);
      expect(v.difference, 20);
      expect(v.totalMessage, '20% left to assign.\nRaise a weight to reach 100%.');
      expect(v.helperMessage, 'Assign the remaining 20% to continue. Each weight is at least 5%.');
      expect(v.canContinue, isFalse);
    });

    test('mockup 13: over 100% with a duplicate and a blank name', () {
      var d = laptopDecision({'price': 40, 'perf': 30, 'design': 30});
      d = d.addCriterion(); // starts at 5% because nothing is left
      final added = d.criteria.last.id;
      d = d.increaseWeight(added); // 10% → total 110%
      d = d.renameCriterion('design', 'price');

      final v = Step2Validation.of(d);
      expect(v.total, 110);
      expect(v.weightStatus, WeightStatus.over);
      expect(v.totalMessage, '10% over.\nLower a weight to reach 100%.');
      expect(v.nameIssues['design']?.message, 'You already have a criterion called “Price”.');
      expect(v.nameIssues[added]?.message, 'Give this criterion a name, or remove it.');
      expect(v.helperMessage, 'Fix 2 names and the total to continue.');
    });
  });

  group('Step 3 – ratings for one criterion', () {
    test('mockup 20: nothing rated yet', () {
      final d = laptopDecision({'price': 40, 'perf': 30, 'design': 30}, rated: false);
      final v = Step3Validation.of(d, 'price');
      expect(v.progressLabel, '0 of 3 options rated');
      expect(v.helperMessage, 'Rate all 3 options to continue. Nothing is pre-selected.');
      expect(v.canContinue, isFalse);
    });

    test('mockup 21: one option still to rate', () {
      final d = laptopDecision({'price': 40, 'perf': 30, 'design': 30}, rated: false)
          .setRating('price', 'b', 5)
          .setRating('price', 'u', 3);
      final v = Step3Validation.of(d, 'price');
      expect(v.progressLabel, '2 of 3 options rated');
      expect(v.helperMessage, 'Rate Gaming laptop to continue.');
    });

    test('two options still to rate', () {
      final d = laptopDecision({'price': 40, 'perf': 30, 'design': 30}, rated: false).setRating('price', 'b', 5);
      expect(Step3Validation.of(d, 'price').helperMessage, 'Rate 2 more options to continue.');
    });

    test('all rated: Next enabled', () {
      final v = Step3Validation.of(mainExample(), 'price');
      expect(v.canContinue, isTrue);
      expect(v.helperMessage, isNull);
    });
  });
}

import '../core/app_limits.dart';
import '../models/decision.dart';
import 'name_rules.dart';

/// Why a name field is invalid.
enum NameError { blank, duplicate, tooLong }

/// Where the weight total stands (drives the Step 2 total box).
enum WeightStatus { under, exact, over }

/// Error messages exactly as written in the approved mockups.
abstract final class ValidationMessages {
  static const titleBlank = 'Give your decision a name.';
  static String titleTooLong() => 'Keep it to ${AppLimits.maxDecisionTitleLength} characters or fewer.';

  static const optionBlank = 'Give this option a name, or remove it.';
  static String optionDuplicate(String name) => '“$name” is already on your list.';

  static const criterionBlank = 'Give this criterion a name, or remove it.';
  static String criterionDuplicate(String name) => 'You already have a criterion called “$name”.';

  static String nameTooLong() => 'Keep names to ${AppLimits.maxNameLength} characters or fewer.';
}

/// Finds blank, duplicate and over-long names in a list.
///
/// The first occurrence of a name is fine; only later repeats are marked as
/// duplicates (matching the design, where the second "budget pick" is flagged).
/// Returns `id → (error, name of the earlier item it duplicates)`.
Map<String, (NameError, String?)> _checkNames(Iterable<({String id, String name})> items) {
  final errors = <String, (NameError, String?)>{};
  final seen = <String, String>{}; // duplicate key → cleaned name of first occurrence
  for (final item in items) {
    if (NameRules.isBlank(item.name)) {
      errors[item.id] = (NameError.blank, null);
      continue;
    }
    if (NameRules.length(item.name) > AppLimits.maxNameLength) {
      errors[item.id] = (NameError.tooLong, null);
      continue;
    }
    final key = NameRules.duplicateKey(item.name);
    final first = seen[key];
    if (first != null) {
      errors[item.id] = (NameError.duplicate, first);
    } else {
      seen[key] = NameRules.clean(item.name);
    }
  }
  return errors;
}

/// Shared shape for a field error that the UI can show under a field.
class FieldIssue {
  const FieldIssue(this.error, this.message);
  final NameError error;
  final String message;
}

/// Step 1 – decision title and options.
class Step1Validation {
  Step1Validation._(this.titleIssue, this.optionIssues, this._decision);

  factory Step1Validation.of(Decision decision) {
    FieldIssue? titleIssue;
    if (NameRules.isBlank(decision.title)) {
      titleIssue = const FieldIssue(NameError.blank, ValidationMessages.titleBlank);
    } else if (NameRules.length(decision.title) > AppLimits.maxDecisionTitleLength) {
      titleIssue = FieldIssue(NameError.tooLong, ValidationMessages.titleTooLong());
    }

    final raw = _checkNames([for (final o in decision.options) (id: o.id, name: o.name)]);
    final optionIssues = {
      for (final e in raw.entries)
        e.key: switch (e.value.$1) {
          NameError.blank => const FieldIssue(NameError.blank, ValidationMessages.optionBlank),
          NameError.duplicate => FieldIssue(NameError.duplicate, ValidationMessages.optionDuplicate(e.value.$2!)),
          NameError.tooLong => FieldIssue(NameError.tooLong, ValidationMessages.nameTooLong()),
        },
    };
    return Step1Validation._(titleIssue, optionIssues, decision);
  }

  final FieldIssue? titleIssue;

  /// Option id → issue. Options without a problem are not in the map.
  final Map<String, FieldIssue> optionIssues;

  final Decision _decision;

  bool get hasEnoughOptions => _decision.options.length >= AppLimits.minOptions;

  int get issueCount => (titleIssue == null ? 0 : 1) + optionIssues.length;

  bool get canContinue => issueCount == 0 && hasEnoughOptions;

  /// True when nothing has been typed yet (title and every option empty).
  bool get isUntouched =>
      NameRules.isBlank(_decision.title) && _decision.options.every((o) => NameRules.isBlank(o.name));

  /// The line under the disabled Next button, or null when Next is enabled.
  String? get helperMessage {
    if (canContinue) return null;
    if (isUntouched) return 'Name your decision and at least ${AppLimits.minOptions} options to continue.';
    return issueCount == 1 ? 'Fix 1 field to continue.' : 'Fix $issueCount fields to continue.';
  }
}

/// Step 2 – criteria names and weights.
class Step2Validation {
  Step2Validation._(this.nameIssues, this.total, this._decision);

  factory Step2Validation.of(Decision decision) {
    final raw = _checkNames([for (final c in decision.criteria) (id: c.id, name: c.name)]);
    final nameIssues = {
      for (final e in raw.entries)
        e.key: switch (e.value.$1) {
          NameError.blank => const FieldIssue(NameError.blank, ValidationMessages.criterionBlank),
          NameError.duplicate =>
            FieldIssue(NameError.duplicate, ValidationMessages.criterionDuplicate(e.value.$2!)),
          NameError.tooLong => FieldIssue(NameError.tooLong, ValidationMessages.nameTooLong()),
        },
    };
    return Step2Validation._(nameIssues, decision.weightTotal, decision);
  }

  /// Criterion id → issue.
  final Map<String, FieldIssue> nameIssues;

  /// Sum of all weights, in percent.
  final int total;

  final Decision _decision;

  WeightStatus get weightStatus => total < AppLimits.requiredWeightTotal
      ? WeightStatus.under
      : total > AppLimits.requiredWeightTotal
          ? WeightStatus.over
          : WeightStatus.exact;

  /// Percent still to assign (under) or to remove (over). 0 when exact.
  int get difference => (AppLimits.requiredWeightTotal - total).abs();

  /// Every weight is between 5% and 100% and on a 5% step.
  bool get weightsInRange => _decision.criteria.every((c) =>
      c.weight >= AppLimits.minWeight && c.weight <= AppLimits.maxWeight && c.weight % AppLimits.weightStep == 0);

  bool get hasEnoughCriteria => _decision.criteria.length >= AppLimits.minCriteria;

  bool get canContinue =>
      nameIssues.isEmpty && weightStatus == WeightStatus.exact && weightsInRange && hasEnoughCriteria;

  /// Text for the total box (two lines, as in the mockups).
  String get totalMessage => switch (weightStatus) {
        WeightStatus.exact => 'Weights add up to 100%.\nYou’re ready for the next step!',
        WeightStatus.under => '$difference% left to assign.\nRaise a weight to reach 100%.',
        WeightStatus.over => '$difference% over.\nLower a weight to reach 100%.',
      };

  /// The line under the disabled Next button, or null when Next is enabled.
  String? get helperMessage {
    if (canContinue) return null;
    final names = nameIssues.length;
    final totalWrong = weightStatus != WeightStatus.exact;
    if (names > 0 && totalWrong) {
      return 'Fix ${names == 1 ? '1 name' : '$names names'} and the total to continue.';
    }
    if (names > 0) return 'Fix ${names == 1 ? '1 name' : '$names names'} to continue.';
    if (weightStatus == WeightStatus.under) {
      return 'Assign the remaining $difference% to continue. Each weight is at least ${AppLimits.minWeight}%.';
    }
    if (weightStatus == WeightStatus.over) return 'Remove $difference% to continue.';
    return 'Check your weights to continue.';
  }
}

/// Step 3 – ratings for one criterion.
class Step3Validation {
  Step3Validation._(this.unratedOptionNames, this.optionCount);

  factory Step3Validation.of(Decision decision, String criterionId) {
    final unrated = decision.unratedOptionsFor(criterionId);
    return Step3Validation._(
      [for (final o in unrated) NameRules.clean(o.name)],
      decision.options.length,
    );
  }

  /// Names of options still to rate, in list order.
  final List<String> unratedOptionNames;
  final int optionCount;

  int get ratedCount => optionCount - unratedOptionNames.length;

  bool get canContinue => unratedOptionNames.isEmpty;

  /// "2 of 3 options rated"
  String get progressLabel => '$ratedCount of $optionCount options rated';

  /// The line under the disabled Next button, or null when Next is enabled.
  String? get helperMessage {
    if (canContinue) return null;
    if (ratedCount == 0) return 'Rate all $optionCount options to continue. Nothing is pre-selected.';
    if (unratedOptionNames.length == 1) return 'Rate ${unratedOptionNames.single} to continue.';
    return 'Rate ${unratedOptionNames.length} more options to continue.';
  }
}

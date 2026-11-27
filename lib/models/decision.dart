import '../core/app_limits.dart';
import '../logic/id_generator.dart';
import '../logic/name_rules.dart';
import 'criterion.dart';
import 'decision_option.dart';

/// A whole decision: the question, the options, the criteria with their
/// weights, and the user's ratings.
///
/// The class is immutable: every edit returns a new `Decision`. This keeps the
/// logic easy to test, and lets Adjust & Re-rank work on a copy while the saved
/// original stays untouched until the user finishes.
class Decision {
  Decision({
    required this.id,
    required this.title,
    required List<DecisionOption> options,
    required List<Criterion> criteria,
    required Map<String, Map<String, int>> ratings,
    required this.createdAt,
    required this.updatedAt,
  })  : options = List.unmodifiable(options),
        criteria = List.unmodifiable(criteria),
        ratings = Map.unmodifiable({
          for (final entry in ratings.entries) entry.key: Map<String, int>.unmodifiable(entry.value),
        });

  /// A fresh decision, matching the Step 1 starting state in the design:
  /// an empty title, two empty options and one criterion holding 100%.
  factory Decision.blank({DateTime? now}) {
    final time = now ?? DateTime.now();
    return Decision(
      id: IdGenerator.next(),
      title: '',
      options: [
        DecisionOption(id: IdGenerator.next(), name: ''),
        DecisionOption(id: IdGenerator.next(), name: ''),
      ],
      criteria: [
        Criterion(id: IdGenerator.next(), name: '', weight: AppLimits.requiredWeightTotal),
      ],
      ratings: const {},
      createdAt: time,
      updatedAt: time,
    );
  }

  final String id;

  /// The question, e.g. "Which laptop to buy?" (as typed).
  final String title;

  /// In the order the user entered them. This order also breaks display ties.
  final List<DecisionOption> options;

  /// In the order the user entered them.
  final List<Criterion> criteria;

  /// `ratings[criterionId][optionId]` = 1–5. A missing entry means "not rated yet".
  final Map<String, Map<String, int>> ratings;

  final DateTime createdAt;
  final DateTime updatedAt;

  // ── Reading ──────────────────────────────────────────────────────────────

  int get weightTotal => criteria.fold(0, (sum, c) => sum + c.weight);

  int? ratingFor(String criterionId, String optionId) => ratings[criterionId]?[optionId];

  /// Options that still need a rating for this criterion, in list order.
  List<DecisionOption> unratedOptionsFor(String criterionId) =>
      [for (final o in options) if (ratingFor(criterionId, o.id) == null) o];

  int ratedCountFor(String criterionId) => options.length - unratedOptionsFor(criterionId).length;

  /// Criteria that are missing at least one rating. After Adjust & Re-rank,
  /// Step 3 only visits these.
  List<Criterion> get criteriaNeedingRatings =>
      [for (final c in criteria) if (unratedOptionsFor(c.id).isNotEmpty) c];

  bool get isFullyRated => criteriaNeedingRatings.isEmpty;

  DecisionOption optionById(String id) => options.firstWhere((o) => o.id == id);
  Criterion criterionById(String id) => criteria.firstWhere((c) => c.id == id);

  // ── Limits (used to enable or disable buttons) ───────────────────────────

  bool get canAddOption => options.length < AppLimits.maxOptions;
  bool get canRemoveOption => options.length > AppLimits.minOptions;
  bool get canAddCriterion => criteria.length < AppLimits.maxCriteria;
  bool get canRemoveCriterion => criteria.length > AppLimits.minCriteria;

  bool canIncreaseWeight(String criterionId) =>
      criterionById(criterionId).weight + AppLimits.weightStep <= AppLimits.maxWeight;

  bool canDecreaseWeight(String criterionId) =>
      criterionById(criterionId).weight - AppLimits.weightStep >= AppLimits.minWeight;

  // ── Editing: title ───────────────────────────────────────────────────────

  Decision withTitle(String title) => _copy(title: title);

  // ── Editing: options ─────────────────────────────────────────────────────

  Decision addOption() {
    _check(canAddOption, 'Cannot add more than ${AppLimits.maxOptions} options.');
    return _copy(options: [...options, DecisionOption(id: IdGenerator.next(), name: '')]);
  }

  Decision renameOption(String optionId, String name) => _copy(
        options: [for (final o in options) o.id == optionId ? o.copyWith(name: name) : o],
      );

  /// Removes the option and every rating given to it.
  Decision removeOption(String optionId) {
    _check(canRemoveOption, 'A decision needs at least ${AppLimits.minOptions} options.');
    return _copy(
      options: [for (final o in options) if (o.id != optionId) o],
      ratings: {
        for (final entry in ratings.entries)
          entry.key: {
            for (final r in entry.value.entries) if (r.key != optionId) r.key: r.value,
          },
      },
    );
  }

  // ── Editing: criteria and weights ────────────────────────────────────────

  /// Adds an empty criterion. Its starting weight is whatever is left to reach
  /// 100%, or the 5% minimum if nothing is left (the total box then shows
  /// "over" until the user rebalances).
  Decision addCriterion() {
    _check(canAddCriterion, 'Cannot add more than ${AppLimits.maxCriteria} criteria.');
    final remaining = AppLimits.requiredWeightTotal - weightTotal;
    final weight = remaining >= AppLimits.minWeight ? remaining : AppLimits.minWeight;
    return _copy(criteria: [...criteria, Criterion(id: IdGenerator.next(), name: '', weight: weight)]);
  }

  Decision renameCriterion(String criterionId, String name) => _copy(
        criteria: [for (final c in criteria) c.id == criterionId ? c.copyWith(name: name) : c],
      );

  /// Removes the criterion and its ratings. If only one criterion is left it
  /// automatically gets the full 100%, as shown in the design.
  Decision removeCriterion(String criterionId) {
    _check(canRemoveCriterion, 'A decision needs at least ${AppLimits.minCriteria} criterion.');
    var remaining = [for (final c in criteria) if (c.id != criterionId) c];
    if (remaining.length == 1) {
      remaining = [remaining.single.copyWith(weight: AppLimits.requiredWeightTotal)];
    }
    return _copy(
      criteria: remaining,
      ratings: {for (final entry in ratings.entries) if (entry.key != criterionId) entry.key: entry.value},
    );
  }

  Decision increaseWeight(String criterionId) {
    _check(canIncreaseWeight(criterionId), 'Weight cannot go above ${AppLimits.maxWeight}%.');
    return _setWeight(criterionId, criterionById(criterionId).weight + AppLimits.weightStep);
  }

  Decision decreaseWeight(String criterionId) {
    _check(canDecreaseWeight(criterionId), 'Weight cannot go below ${AppLimits.minWeight}%.');
    return _setWeight(criterionId, criterionById(criterionId).weight - AppLimits.weightStep);
  }

  Decision _setWeight(String criterionId, int weight) => _copy(
        criteria: [for (final c in criteria) c.id == criterionId ? c.copyWith(weight: weight) : c],
      );

  // ── Editing: ratings ─────────────────────────────────────────────────────

  Decision setRating(String criterionId, String optionId, int rating) {
    if (rating < AppLimits.minRating || rating > AppLimits.maxRating) {
      throw ArgumentError.value(rating, 'rating', 'must be ${AppLimits.minRating}–${AppLimits.maxRating}');
    }
    return _copy(ratings: {
      ...ratings,
      criterionId: {...?ratings[criterionId], optionId: rating},
    });
  }

  // ── Saving ───────────────────────────────────────────────────────────────

  /// A copy with every name cleaned (trimmed, single spaces). Call this before
  /// computing results and saving to History.
  Decision cleaned({DateTime? now}) => _copy(
        title: NameRules.clean(title),
        options: [for (final o in options) o.copyWith(name: NameRules.clean(o.name))],
        criteria: [for (final c in criteria) c.copyWith(name: NameRules.clean(c.name))],
        updatedAt: now ?? DateTime.now(),
      );

  static const int schemaVersion = 1;

  Map<String, Object?> toJson() => {
        'v': schemaVersion,
        'id': id,
        'title': title,
        'options': [for (final o in options) o.toJson()],
        'criteria': [for (final c in criteria) c.toJson()],
        'ratings': ratings,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Decision.fromJson(Map<String, Object?> json) {
    final rawRatings = (json['ratings'] as Map?) ?? const {};
    return Decision(
      id: json['id']! as String,
      title: json['title']! as String,
      options: [
        for (final o in json['options']! as List) DecisionOption.fromJson(Map<String, Object?>.from(o as Map)),
      ],
      criteria: [
        for (final c in json['criteria']! as List) Criterion.fromJson(Map<String, Object?>.from(c as Map)),
      ],
      ratings: {
        for (final entry in rawRatings.entries)
          entry.key as String: {
            for (final r in (entry.value as Map).entries) r.key as String: r.value as int,
          },
      },
      createdAt: DateTime.parse(json['createdAt']! as String),
      updatedAt: DateTime.parse(json['updatedAt']! as String),
    );
  }

  // ── Internals ────────────────────────────────────────────────────────────

  Decision _copy({
    String? title,
    List<DecisionOption>? options,
    List<Criterion>? criteria,
    Map<String, Map<String, int>>? ratings,
    DateTime? updatedAt,
  }) =>
      Decision(
        id: id,
        title: title ?? this.title,
        options: options ?? this.options,
        criteria: criteria ?? this.criteria,
        ratings: ratings ?? this.ratings,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static void _check(bool ok, String message) {
    if (!ok) throw StateError(message);
  }
}

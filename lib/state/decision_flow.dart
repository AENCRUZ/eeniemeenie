import 'package:flutter/foundation.dart';

import '../logic/name_rules.dart';
import '../logic/scoring.dart';
import '../models/criterion.dart';
import '../models/decision.dart';

/// State for the 3-step decision flow and Adjust & Re-rank (Provider).
///
/// Holds the draft [Decision] while the user is on Steps 1–3, which criterion
/// Step 3 is showing, and the final ranking once ratings are complete.
/// All editing goes through the immutable [Decision] methods, so every rule in
/// `AppLimits` is still enforced by the models.
///
/// **Adjust & Re-rank:** [startAdjust] copies the finished decision into the
/// draft. While adjusting, [result] still holds the original ranking, so the
/// original is untouched (and still what Results and History show) until
/// [finish] is called. [cancelAdjust] throws the copy away.
class DecisionFlow extends ChangeNotifier {
  Decision _decision = Decision.blank();
  List<String> _queue = const [];
  int _queueIndex = 0;
  RankingResult? _result;
  bool _adjusting = false;
  RankingResult? _before;
  RankingResult? _updatedFrom;

  /// The draft currently being edited (names as typed, not yet trimmed).
  Decision get decision => _decision;

  /// True while the user is in Adjust & Re-rank (a copy of a finished decision).
  bool get isAdjusting => _adjusting;

  /// The ranking shown on Results and Details; null until the user finishes.
  /// While adjusting this is still the original ranking.
  RankingResult? get result => _result;

  /// The ranking before the last Adjust & Re-rank, when [result] came from
  /// one. Null for a decision that was never adjusted.
  RankingResult? get updatedFrom => _updatedFrom;

  /// Criteria Step 3 will visit, in order: all of them normally, only those
  /// still missing ratings while adjusting. Set by [beginRating].
  List<Criterion> get ratingQueue => [for (final id in _queue) _decision.criterionById(id)];

  /// Criteria the user already rated and Adjust & Re-rank keeps as they are.
  List<Criterion> get keptCriteria => [
        for (final c in _decision.criteria)
          if (!_queue.contains(c.id)) c,
      ];

  /// 0-based position in the [ratingQueue].
  int get criterionIndex => _queueIndex;

  Criterion get currentCriterion => _decision.criterionById(_queue[_queueIndex]);

  /// 1-based position of the current criterion among all criteria
  /// ("Criterion 4 of 4").
  int get currentCriterionPosition => _decision.criteria.indexWhere((c) => c.id == currentCriterion.id) + 1;

  bool get isLastCriterion => _queueIndex >= _queue.length - 1;

  /// The criterion after the current one, or null on the last.
  Criterion? get nextCriterion => isLastCriterion ? null : _decision.criterionById(_queue[_queueIndex + 1]);

  /// True once the user has typed or rated anything (decides whether leaving
  /// needs a confirmation).
  bool get hasProgress =>
      !NameRules.isBlank(_decision.title) ||
      _decision.options.any((o) => !NameRules.isBlank(o.name)) ||
      _decision.criteria.any((c) => !NameRules.isBlank(c.name)) ||
      _decision.ratings.values.any((r) => r.isNotEmpty);

  /// Begins a brand-new decision.
  void start() {
    _decision = Decision.blank();
    _queue = const [];
    _queueIndex = 0;
    _result = null;
    _adjusting = false;
    _before = null;
    _updatedFrom = null;
    notifyListeners();
  }

  /// Applies an edit such as `(d) => d.addOption()`.
  void edit(Decision Function(Decision d) change) {
    _decision = change(_decision);
    // While adjusting, the original result stays as it is.
    if (!_adjusting) _result = null;
    notifyListeners();
  }

  /// Step 3: decides which criteria need ratings and starts at the first.
  /// Returns false when there is nothing to rate (only possible while
  /// adjusting, e.g. after changing weights only).
  bool beginRating() {
    _queue = [
      for (final c in _adjusting ? _decision.criteriaNeedingRatings : _decision.criteria) c.id,
    ];
    _queueIndex = 0;
    notifyListeners();
    return _queue.isNotEmpty;
  }

  void goToNextCriterion() {
    if (isLastCriterion) return;
    _queueIndex++;
    notifyListeners();
  }

  /// Returns false if already on the first criterion.
  bool previousCriterion() {
    if (_queueIndex == 0) return false;
    _queueIndex--;
    notifyListeners();
    return true;
  }

  /// Starts Adjust & Re-rank from the finished decision.
  void startAdjust() {
    final current = _result;
    if (current == null) return;
    _adjusting = true;
    _before = current;
    _decision = current.decision;
    _queue = const [];
    _queueIndex = 0;
    notifyListeners();
  }

  /// Leaves Adjust & Re-rank without applying anything: the copy is dropped
  /// and the original decision and result stay as they were.
  void cancelAdjust() {
    if (!_adjusting) return;
    _adjusting = false;
    _before = null;
    _decision = _result?.decision ?? _decision;
    _queue = const [];
    _queueIndex = 0;
    notifyListeners();
  }

  /// Cleans the names and computes the ranking. Requires every rating.
  void finish() {
    _decision = _decision.cleaned();
    _result = Scoring.rank(_decision);
    _updatedFrom = _adjusting ? _before : null;
    _adjusting = false;
    _before = null;
    notifyListeners();
  }
}

import '../core/app_limits.dart';
import '../models/criterion.dart';
import '../models/decision.dart';
import '../models/decision_option.dart';

/// How one criterion contributed to one option's score.
class Contribution {
  const Contribution({required this.criterion, required this.rating});

  final Criterion criterion;

  /// The user's rating, 1–5.
  final int rating;

  /// `weight × rating` – kept as a whole number so comparisons are exact.
  int get _scaled => criterion.weight * rating;

  /// Points this criterion adds to the score: rating ÷ 5 × weight.
  /// With weights in 5% steps this is always a whole number.
  double get points => _scaled / AppLimits.maxRating;
}

/// One option's score and rank.
class OptionScore {
  OptionScore._(this.option, this.contributions, this.rank, this.isTied);

  final DecisionOption option;

  /// In the same order as the decision's criteria.
  final List<Contribution> contributions;

  /// Competition ranking: equal scores share a rank (1, 1, 3).
  final int rank;

  /// True if another option has exactly the same score.
  final bool isTied;

  int get _scaled => contributions.fold(0, (sum, c) => sum + c._scaled);

  /// Match score out of 100.
  double get score => _scaled / AppLimits.maxRating;

  /// Score as shown on screen ("78%").
  int get displayScore => score.round();

  /// The criterion that added the most points. If two add the same, the one
  /// the user rated higher wins, then the more important one, then the first.
  Contribution get strongest {
    var best = contributions.first;
    for (final c in contributions.skip(1)) {
      final better = c._scaled > best._scaled ||
          (c._scaled == best._scaled && c.rating > best.rating) ||
          (c._scaled == best._scaled && c.rating == best.rating && c.criterion.weight > best.criterion.weight);
      if (better) best = c;
    }
    return best;
  }

  /// The criterion this option was rated lowest on (ties: the more important one).
  Contribution get weakest {
    var worst = contributions.first;
    for (final c in contributions.skip(1)) {
      if (c.rating < worst.rating || (c.rating == worst.rating && c.criterion.weight > worst.criterion.weight)) {
        worst = c;
      }
    }
    return worst;
  }

  Contribution contributionFor(String criterionId) =>
      contributions.firstWhere((c) => c.criterion.id == criterionId);
}

/// The full ranking for a decision.
class RankingResult {
  RankingResult._(this.decision, this.ranked);

  final Decision decision;

  /// Highest score first. Equal scores keep the order the user entered the options.
  final List<OptionScore> ranked;

  /// Every option ranked first (more than one when there is a tie).
  List<OptionScore> get winners => [for (final s in ranked) if (s.rank == 1) s];

  bool get isTopTie => winners.length > 1;

  /// The criterion with the highest weight (first one if several share it).
  Criterion get topPriority =>
      decision.criteria.reduce((best, c) => c.weight > best.weight ? c : best);

  OptionScore scoreFor(String optionId) => ranked.firstWhere((s) => s.option.id == optionId);
}

/// Turns a fully rated decision into a ranking.
///
/// Score for each option = Σ (rating ÷ 5 × weight) over all criteria, giving a
/// match score out of 100. Everything runs locally on the device.
abstract final class Scoring {
  static RankingResult rank(Decision decision) {
    if (!decision.isFullyRated) {
      throw ArgumentError('Every option must be rated on every criterion before ranking.');
    }

    final unsorted = [
      for (final option in decision.options)
        (
          option: option,
          contributions: [
            for (final criterion in decision.criteria)
              Contribution(criterion: criterion, rating: decision.ratingFor(criterion.id, option.id)!),
          ],
        ),
    ];

    int scaledOf(List<Contribution> cs) => cs.fold(0, (sum, c) => sum + c._scaled);

    // Sort by score, highest first. Dart's List.sort is not guaranteed stable,
    // so ties fall back to the original option order explicitly.
    final order = {for (var i = 0; i < decision.options.length; i++) decision.options[i].id: i};
    unsorted.sort((a, b) {
      final byScore = scaledOf(b.contributions).compareTo(scaledOf(a.contributions));
      return byScore != 0 ? byScore : order[a.option.id]!.compareTo(order[b.option.id]!);
    });

    final counts = <int, int>{};
    for (final entry in unsorted) {
      final s = scaledOf(entry.contributions);
      counts[s] = (counts[s] ?? 0) + 1;
    }

    final ranked = <OptionScore>[];
    for (var i = 0; i < unsorted.length; i++) {
      final s = scaledOf(unsorted[i].contributions);
      // Competition ranking: rank = 1 + number of options with a higher score.
      final rank = i > 0 && scaledOf(unsorted[i - 1].contributions) == s ? ranked[i - 1].rank : i + 1;
      ranked.add(OptionScore._(unsorted[i].option, unsorted[i].contributions, rank, counts[s]! > 1));
    }

    return RankingResult._(decision, List.unmodifiable(ranked));
  }
}

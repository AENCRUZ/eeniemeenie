import 'name_rules.dart';
import 'scoring.dart';

/// Plain-language explanations of a ranking, generated on the device from the
/// computed points. They describe the result; they never tell the user what
/// to choose.
abstract final class Insights {
  /// Shown under the "What stood out" summary on Results.
  static const String disclaimer = 'Based only on your weights and ratings. The final choice is always yours.';

  /// The line on each result card: "Strongest on Design (+30)".
  static String cardReason(OptionScore score) {
    final s = score.strongest;
    return 'Strongest on ${_name(s.criterion.name)} (+${formatPoints(s.points)})';
  }

  /// The short "What stood out" paragraph on Results.
  static String resultsSummary(RankingResult result) {
    final winners = result.winners;

    if (result.isTopTie) {
      final score = winners.first.displayScore;
      final names = joinNames([for (final w in winners) _name(w.option.name)]);
      final strengths = {for (final w in winners) w.strongest.criterion.id};
      const nudge = 'Try fine-tuning your weights, or trust your gut. You know best.';
      if (winners.length == 2 && strengths.length == 2) {
        final a = winners[0], b = winners[1];
        return 'It’s a tie at $score%! ${_name(a.option.name)} wins on ${_name(a.strongest.criterion.name)}, '
            '${_name(b.option.name)} on ${_name(b.strongest.criterion.name)}. $nudge';
      }
      return 'It’s a tie at $score% between $names! $nudge';
    }

    final top = winners.single;
    final topName = _name(top.option.name);
    final criteria = result.decision.criteria;

    if (criteria.length == 1) {
      return '$topName got the highest rating for ${_name(criteria.single.name)}.';
    }

    final allSolid = top.contributions.every((c) => c.rating >= 3);
    final first = allSolid
        ? '$topName came first because it scored well on ${_allCriteria(criteria.length)}.'
        : '$topName came first, mostly thanks to ${_name(top.strongest.criterion.name)} '
            '(+${formatPoints(top.strongest.points)}).';

    // Did another option lead on the user's top priority?
    final priority = result.topPriority;
    final best = result.ranked
        .map((s) => s.contributionFor(priority.id).rating)
        .reduce((a, b) => a > b ? a : b);
    final leaders = [for (final s in result.ranked) if (s.contributionFor(priority.id).rating == best) s];
    if (leaders.length == 1 && leaders.single.option.id != top.option.id) {
      final leader = leaders.single;
      final weak = leader.weakest.criterion;
      final behind = weak.id == priority.id ? '' : ', but fell behind on ${_name(weak.name)}';
      return '$first ${_name(leader.option.name)} led on ${_name(priority.name)}, your top priority$behind.';
    }

    final second = result.ranked[1];
    final gap = formatPoints(top.score - second.score);
    return '$first ${_name(second.option.name)} came second, $gap ${gap == '1' ? 'point' : 'points'} behind.';
  }

  /// One sentence per option for the "What stood out" list on Decision Details.
  static List<String> detailsHighlights(RankingResult result) {
    final priority = result.topPriority;
    return [
      for (final s in result.ranked)
        () {
          final name = _name(s.option.name);
          final crit = _name(s.strongest.criterion.name);
          final pts = formatPoints(s.strongest.points);
          if (s.rank == 1 && !result.isTopTie) return '$name came out on top thanks to $crit (+$pts).';
          if (s.rank == 1) return '$name tied for first, led by $crit (+$pts).';
          if (s.strongest.criterion.id == priority.id) {
            return '$name earned the most from $crit, your biggest priority.';
          }
          return '$name earned the most from $crit (+$pts).';
        }(),
    ];
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// 30 → "30", 12.5 → "12.5".
  static String formatPoints(double points) {
    final rounded = (points * 10).round() / 10;
    return rounded == rounded.roundToDouble() ? rounded.toInt().toString() : rounded.toStringAsFixed(1);
  }

  /// ["A"] → "A"; ["A", "B"] → "A and B"; ["A", "B", "C"] → "A, B and C".
  static String joinNames(List<String> names) {
    if (names.length <= 1) return names.join();
    return '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  }

  static const _numberWords = ['zero', 'one', 'two', 'three', 'four', 'five', 'six'];

  static String _allCriteria(int n) {
    if (n == 2) return 'both criteria';
    final word = n < _numberWords.length ? _numberWords[n] : '$n';
    return 'all $word criteria';
  }

  static String _name(String raw) => NameRules.clean(raw);
}

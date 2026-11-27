import 'package:intl/intl.dart';

import '../models/decision.dart';
import 'insights.dart';
import 'scoring.dart';

/// Text and grouping for the History list and the saved-decision Summary.
abstract final class HistoryText {
  /// The pink chip on a History card.
  ///
  /// One winner: "Top match: Ultrabook · 78%". Two tied: "Tie: Budget pick &
  /// Ultrabook · 76%" (names in the order they were entered). Three or more:
  /// "Tie: 3 options · 76%".
  static String topMatchChip(RankingResult result) {
    final winners = result.winners;
    final score = winners.first.displayScore;
    if (winners.length == 1) return 'Top match: ${winners.single.option.name} · $score%';
    if (winners.length == 2) return 'Tie: ${winners[0].option.name} & ${winners[1].option.name} · $score%';
    return 'Tie: ${winners.length} options · $score%';
  }

  /// "Top match" or, on a tie, "Top match (tie)".
  static String summaryCardLabel(RankingResult result) => result.isTopTie ? 'Top match (tie)' : 'Top match';

  /// The big name on the Summary card: the winner, or the tied names.
  static String summaryCardNames(RankingResult result) =>
      Insights.joinNames([for (final w in result.winners) w.option.name]);

  /// "Nov 24 · 3 options"
  static String cardSubtitle(Decision decision) =>
      '${DateFormat('MMM d').format(decision.updatedAt)} · ${decision.options.length} options';

  /// "Decided on Nov 24, 2026" (uses `updatedAt`).
  static String decidedOn(Decision decision) => 'Decided on ${DateFormat('MMM d, y').format(decision.updatedAt)}';

  /// Splits items into "THIS WEEK" (the last 7 days) and "EARLIER", each
  /// newest first by [dateOf].
  static ({List<T> thisWeek, List<T> earlier}) groupByWeek<T>(
    Iterable<T> items,
    DateTime Function(T item) dateOf,
    DateTime now,
  ) {
    final sorted = items.toList()..sort((a, b) => dateOf(b).compareTo(dateOf(a)));
    final cutoff = now.subtract(const Duration(days: 7));
    return (
      thisWeek: [
        for (final i in sorted)
          if (dateOf(i).isAfter(cutoff)) i,
      ],
      earlier: [
        for (final i in sorted)
          if (!dateOf(i).isAfter(cutoff)) i,
      ],
    );
  }
}

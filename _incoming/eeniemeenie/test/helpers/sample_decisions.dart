import 'package:eeniemeenie/models/criterion.dart';
import 'package:eeniemeenie/models/decision.dart';
import 'package:eeniemeenie/models/decision_option.dart';

/// The "Which laptop to buy?" example used throughout the approved mockups.
///
/// Ratings (1–5):            Price  Performance  Design  (Battery)
///   Budget pick (b)           5         2          3        3
///   Gaming laptop (g)         2         5          3        2
///   Ultrabook (u)             3         4          5        5
final DateTime sampleTime = DateTime(2026, 11, 24, 10, 30);

const _ratings = {
  'price': {'b': 5, 'g': 2, 'u': 3},
  'perf': {'b': 2, 'g': 5, 'u': 4},
  'design': {'b': 3, 'g': 3, 'u': 5},
  'battery': {'b': 3, 'g': 2, 'u': 5},
};

const _names = {'price': 'Price', 'perf': 'Performance', 'design': 'Design', 'battery': 'Battery'};

/// Builds the laptop decision with the given weights, e.g. `{'price': 40, 'perf': 30, 'design': 30}`.
Decision laptopDecision(Map<String, int> weights, {bool rated = true}) => Decision(
      id: 'd1',
      title: 'Which laptop to buy?',
      options: const [
        DecisionOption(id: 'b', name: 'Budget pick'),
        DecisionOption(id: 'g', name: 'Gaming laptop'),
        DecisionOption(id: 'u', name: 'Ultrabook'),
      ],
      criteria: [
        for (final e in weights.entries) Criterion(id: e.key, name: _names[e.key]!, weight: e.value),
      ],
      ratings: rated ? {for (final id in weights.keys) id: _ratings[id]!} : const {},
      createdAt: sampleTime,
      updatedAt: sampleTime,
    );

/// Results screen (06): 40 / 30 / 30 → Ultrabook 78, Budget pick 70, Gaming laptop 64.
Decision mainExample() => laptopDecision({'price': 40, 'perf': 30, 'design': 30});

/// Tie screen (15): 50 / 20 / 30 → Ultrabook 76, Budget pick 76, Gaming laptop 58.
Decision tieExample() => laptopDecision({'price': 50, 'perf': 20, 'design': 30});

/// Adjust & Re-rank (24): 30 / 30 / 20 / 20 → Ultrabook 82, Budget pick 66, Gaming laptop 62.
Decision adjustedExample() => laptopDecision({'price': 30, 'perf': 30, 'design': 20, 'battery': 20});

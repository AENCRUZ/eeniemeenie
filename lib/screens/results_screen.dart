import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/motion.dart';
import '../logic/insights.dart';
import '../state/decision_flow.dart';
import '../state/history_state.dart';
import '../widgets/buttons.dart';
import '../widgets/feedback.dart';
import '../widgets/result_widgets.dart';
import '../widgets/screen_layout.dart';
import '../widgets/stagger_in.dart';
import 'details_screen.dart';
import 'flow_navigation.dart';
import 'step2_screen.dart';

/// Results (design/mockups/Results.html and ResultsTie.html).
///
/// Shows "Saved to your History" once the decision has been stored.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<DecisionFlow>();
    final result = flow.result;
    final updatedFrom = flow.updatedFrom;
    final updated = updatedFrom != null;
    final saved = context.watch<HistoryState>().contains(flow.decision.id);

    // Everything below the header reveals top to bottom, after the page has
    // mostly slid in. Keys keep each piece's animation when others come or go
    // (e.g. "Saved to your History" appearing a moment later).
    var order = 0;
    Widget reveal(String key, Widget child) =>
        StaggerIn(key: ValueKey(key), index: order++, leadIn: Motion.resultsLeadIn, child: child);

    return EenieScreen(
      onBack: () => goHome(context),
      onHome: () => goHome(context),
      children: [
        reveal('title', ScreenTitle(updated ? 'Here’s your updated ranking!' : 'Here’s your ranking!')),
        if (saved)
          reveal(
            'saved',
            updated
                ? const StatusNote(icon: Icons.sync_rounded, text: 'Updated in your History (no duplicate)')
                : const StatusNote(icon: Icons.check_circle_outline_rounded, text: 'Saved to your History'),
          ),
        if (result == null)
          reveal('empty', const StatusNote(icon: Icons.info_outline_rounded, text: 'No result yet'))
        else ...[
          for (final s in result.ranked)
            reveal(
              'card-${s.option.name}',
              ResultCard(
                rank: s.rank,
                name: s.option.name,
                score: s.displayScore,
                highlighted: s.rank == 1,
                tag: s.isTied && s.rank == 1 ? 'Tie' : null,
                reason: Insights.cardReason(s),
              ),
            ),
          reveal(
            'stood-out',
            WhatStoodOutBox(
              text: (updatedFrom == null ? null : Insights.adjustedSummary(updatedFrom, result)) ??
                  Insights.resultsSummary(result),
              disclaimer: Insights.disclaimer,
            ),
          ),
        ],
        // Works on a copy: the saved result stays as it is until the user
        // finishes (leaving earlier keeps the original).
        if (result != null)
          reveal(
            'adjust',
            AccentButton(
              label: 'Adjust & Re-rank',
              icon: Icons.refresh_rounded,
              onPressed: () {
                flow.startAdjust();
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Step2Screen()));
              },
            ),
          ),
        reveal(
          'details',
          OutlinePillButton(
            label: 'View Decision Details',
            icon: Icons.bar_chart_rounded,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DetailsScreen())),
          ),
        ),
      ],
    );
  }
}

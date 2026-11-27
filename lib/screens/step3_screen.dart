import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/insights.dart';
import '../logic/validation.dart';
import '../state/decision_flow.dart';
import '../widgets/buttons.dart';
import '../widgets/feedback.dart';
import '../widgets/rating_widgets.dart';
import '../widgets/screen_layout.dart';
import 'flow_navigation.dart';

/// Step 3 – rate every option 1–5, one criterion at a time. No rating is
/// pre-selected.
class Step3Screen extends StatefulWidget {
  const Step3Screen({super.key});

  @override
  State<Step3Screen> createState() => _Step3ScreenState();
}

class _Step3ScreenState extends State<Step3Screen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<DecisionFlow>();
    final d = flow.decision;
    final criterion = flow.currentCriterion;
    final v = Step3Validation.of(d, criterion.id);
    final last = flow.isLastCriterion;

    return FlowBackGuard(
      child: EenieScreen(
      scrollController: _scroll,
      onBack: () => leaveFlow(context, toHome: false),
      onHome: () => leaveFlow(context),
      children: [
        if (flow.isAdjusting) _NewCriteriaBanner(flow: flow),
        const StepIndicator(step: 3, label: 'Rate your options'),
        const ScreenTitle('How does each\noption do?'),
        CriterionHeaderCard(
          index: flow.currentCriterionPosition,
          total: d.criteria.length,
          name: criterion.name,
          weight: criterion.weight,
          progressLabel: v.progressLabel,
          complete: v.canContinue,
          isNew: flow.isAdjusting,
        ),
        InfoBox.text(
          '1 = poor fit · 5 = great fit for you.\n'
          'Higher means a better fit for you. For costs like price, cheaper earns a higher rating.',
          leading: const TipIcon(),
        ),
        for (final o in d.options)
          RatingCard(
            key: ValueKey('rate-${criterion.id}-${o.id}'),
            optionName: o.name.trim(),
            rating: d.ratingFor(criterion.id, o.id),
            flagged: v.ratedCount > 0 && d.ratingFor(criterion.id, o.id) == null,
            onRate: (r) => flow.edit((x) => x.setRating(criterion.id, o.id, r)),
          ),
        PrimaryButton(
          label: last ? 'See results' : 'Next: ${flow.nextCriterion!.name.trim()}',
          onPressed: v.canContinue
              ? () {
                  if (last) {
                    finishAndShowResults(context);
                  } else {
                    flow.goToNextCriterion();
                    _toTop();
                  }
                }
              : null,
          helper: v.helperMessage,
          helperIsError: v.ratedCount > 0,
        ),
      ],
      ),
    );
  }
}

/// Adjust & Re-rank banner: how many criteria still need ratings, and which
/// earlier ratings are kept.
class _NewCriteriaBanner extends StatelessWidget {
  const _NewCriteriaBanner({required this.flow});

  final DecisionFlow flow;

  @override
  Widget build(BuildContext context) {
    final count = flow.ratingQueue.length;
    return AdjustBanner(
      title: count == 1 ? '1 new criterion to rate' : '$count new criteria to rate',
      message: 'Your earlier ratings for ${Insights.joinNames([for (final c in flow.keptCriteria) c.name.trim()])} are kept.',
    );
  }
}

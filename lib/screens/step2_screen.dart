import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_limits.dart';
import '../logic/name_rules.dart';
import '../logic/validation.dart';
import '../state/decision_flow.dart';
import '../widgets/buttons.dart';
import '../widgets/feedback.dart';
import '../widgets/inputs.dart';
import '../widgets/screen_layout.dart';
import 'flow_navigation.dart';
import 'step3_screen.dart';

/// Step 2 – 1–6 criteria and their importance weights (total exactly 100%).
class Step2Screen extends StatefulWidget {
  const Step2Screen({super.key});

  @override
  State<Step2Screen> createState() => _Step2ScreenState();
}

class _Step2ScreenState extends State<Step2Screen> {
  final Set<String> _touched = {};

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<DecisionFlow>();
    final d = flow.decision;
    final v = Step2Validation.of(d);

    return FlowBackGuard(
      child: EenieScreen(
      onBack: () => leaveFlow(context, toHome: false),
      onHome: () => leaveFlow(context),
      children: [
        if (flow.isAdjusting)
          AdjustBanner(
            title: 'Adjusting “${NameRules.clean(d.title)}”',
            message: 'Your options, weights and ratings are kept. Leaving now keeps your original result.',
          ),
        const StepIndicator(step: 2, label: 'Your criteria'),
        const ScreenTitle('What matters most?', subtitle: 'Add your criteria and\nset importance weights.'),
        ListHeading(title: 'Your criteria', rule: '1–6', count: d.criteria.length, max: AppLimits.maxCriteria),
        for (final (i, c) in d.criteria.indexed)
          CriterionRow(
            key: ValueKey(c.id),
            index: i + 1,
            name: c.name,
            weight: c.weight,
            error: _touched.contains(c.id) ? v.nameIssues[c.id]?.message : null,
            onTouched: () => setState(() => _touched.add(c.id)),
            onNameChanged: (t) => flow.edit((x) => x.renameCriterion(c.id, t)),
            onDecrease: d.canDecreaseWeight(c.id) ? () => flow.edit((x) => x.decreaseWeight(c.id)) : null,
            onIncrease: d.canIncreaseWeight(c.id) ? () => flow.edit((x) => x.increaseWeight(c.id)) : null,
            onRemove: d.canRemoveCriterion ? () => flow.edit((x) => x.removeCriterion(c.id)) : null,
          ),
        if (!d.canRemoveCriterion)
          const HelperLine('At least 1 criterion is needed. With one, it gets the full 100%.'),
        AddRowButton(
          label: 'Add criterion',
          onPressed: d.canAddCriterion ? () => flow.edit((x) => x.addCriterion()) : null,
        ),
        if (!d.canAddCriterion)
          const HelperLine('You’ve reached the maximum of ${AppLimits.maxCriteria} criteria.'),
        WeightTotalBox(validation: v),
        PrimaryButton(
          label: 'Next',
          onPressed: v.canContinue
              ? () {
                  final needsRatings = flow.beginRating();
                  if (needsRatings) {
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Step3Screen()));
                  } else {
                    // Adjusting with nothing new to rate (e.g. only weights changed).
                    finishAndShowResults(context);
                  }
                }
              : null,
          helper: v.helperMessage,
        ),
      ],
      ),
    );
  }
}

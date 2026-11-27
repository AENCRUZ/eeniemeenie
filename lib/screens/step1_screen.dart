import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_limits.dart';
import '../logic/validation.dart';
import '../state/decision_flow.dart';
import '../widgets/buttons.dart';
import '../widgets/feedback.dart';
import '../widgets/inputs.dart';
import '../widgets/screen_layout.dart';
import 'flow_navigation.dart';
import 'step2_screen.dart';

/// Step 1 – name the decision and list 2–6 options.
class Step1Screen extends StatefulWidget {
  const Step1Screen({super.key});

  @override
  State<Step1Screen> createState() => _Step1ScreenState();
}

class _Step1ScreenState extends State<Step1Screen> {
  /// Fields the user has visited; errors only show for these.
  final Set<String> _touched = {};

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<DecisionFlow>();
    final d = flow.decision;
    final v = Step1Validation.of(d);

    return FlowBackGuard(
      child: EenieScreen(
      onBack: () => leaveFlow(context),
      onHome: () => leaveFlow(context),
      children: [
        const StepIndicator(step: 1, label: 'Your options'),
        const ScreenTitle('What do you\nneed help deciding on?'),
        EenieTextField(
          value: d.title,
          onChanged: (t) => flow.edit((x) => x.withTitle(t)),
          onTouched: () => setState(() => _touched.add('title')),
          semanticLabel: 'Decision',
          variant: FieldVariant.title,
          hint: 'e.g. Which laptop to buy?',
          maxLength: AppLimits.maxDecisionTitleLength,
          error: _touched.contains('title') ? v.titleIssue?.message : null,
        ),
        ListHeading(title: 'Your options', rule: '2–6', count: d.options.length, max: AppLimits.maxOptions),
        for (final (i, o) in d.options.indexed)
          EenieTextField(
            key: ValueKey(o.id),
            value: o.name,
            onChanged: (t) => flow.edit((x) => x.renameOption(o.id, t)),
            onTouched: () => setState(() => _touched.add(o.id)),
            semanticLabel: 'Option ${i + 1} name',
            hint: 'Option ${i + 1}',
            maxLength: AppLimits.maxNameLength,
            error: _touched.contains(o.id) ? v.optionIssues[o.id]?.message : null,
            trailing: RemoveButton(
              itemLabel: o.name.trim().isEmpty ? 'option ${i + 1}' : o.name.trim(),
              onPressed: d.canRemoveOption ? () => flow.edit((x) => x.removeOption(o.id)) : null,
            ),
          ),
        AddRowButton(
          label: 'Add another option',
          onPressed: d.canAddOption ? () => flow.edit((x) => x.addOption()) : null,
        ),
        if (!d.canAddOption)
          const HelperLine('You’ve reached the maximum of ${AppLimits.maxOptions} options.'),
        PrimaryButton(
          label: 'Next',
          onPressed: v.canContinue
              ? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Step2Screen()))
              : null,
          helper: v.helperMessage,
          helperIsError: !v.isUntouched,
        ),
      ],
      ),
    );
  }
}

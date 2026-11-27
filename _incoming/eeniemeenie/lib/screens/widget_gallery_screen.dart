import 'package:flutter/material.dart';

import '../core/app_limits.dart';
import '../logic/insights.dart';
import '../logic/scoring.dart';
import '../logic/validation.dart';
import '../models/criterion.dart';
import '../models/decision.dart';
import '../models/decision_option.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/buttons.dart';
import '../widgets/decorations.dart';
import '../widgets/dialogs.dart';
import '../widgets/feedback.dart';
import '../widgets/inputs.dart';
import '../widgets/rating_widgets.dart';
import '../widgets/result_widgets.dart';
import '../widgets/screen_layout.dart';

/// TEMPORARY screen for build step 3.
///
/// Shows every reusable widget, wired to the real step 2 logic, so you can try
/// them on a phone: edit names, change weights, tap ratings, open the dialogs.
/// It is replaced by the real screens in step 4.
class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  late Decision _d = _sample();
  final Set<String> _touched = {};
  NavTab _tab = NavTab.home;

  static Decision _sample() {
    final now = DateTime.now();
    return Decision(
      id: 'gallery',
      title: 'Which laptop to buy?',
      options: const [
        DecisionOption(id: 'b', name: 'Budget pick'),
        DecisionOption(id: 'g', name: 'Gaming laptop'),
        DecisionOption(id: 'u', name: 'Ultrabook'),
      ],
      criteria: const [
        Criterion(id: 'price', name: 'Price', weight: 40),
        Criterion(id: 'perf', name: 'Performance', weight: 30),
        Criterion(id: 'design', name: 'Design', weight: 30),
      ],
      ratings: const {
        'price': {'b': 5, 'u': 3}, // Gaming laptop left unrated on purpose
        'perf': {'b': 2, 'g': 5, 'u': 4},
        'design': {'b': 3, 'g': 3, 'u': 5},
      },
      createdAt: now,
      updatedAt: now,
    );
  }

  void _update(Decision d) => setState(() => _d = d);

  @override
  Widget build(BuildContext context) {
    final step1 = Step1Validation.of(_d);
    final step2 = Step2Validation.of(_d);
    final price = _d.criteria.firstWhere((c) => c.id == 'price', orElse: () => _d.criteria.first);
    final step3 = Step3Validation.of(_d, price.id);
    final RankingResult? ranking = _d.isFullyRated ? Scoring.rank(_d) : null;

    String? optionError(String id) => _touched.contains(id) ? step1.optionIssues[id]?.message : null;
    String? criterionError(String id) => _touched.contains(id) ? step2.nameIssues[id]?.message : null;

    return EenieScreen(
      onBack: () {},
      onHome: () {},
      bottomNavigationBar: EenieBottomNav(current: _tab, onSelect: (t) => setState(() => _tab = t)),
      children: [
        const StepIndicator(step: 1, label: 'Your options'),
        const ScreenTitle('Widget gallery', subtitle: 'Every piece from the design,\nwired to the real logic.'),

        // ── Step 1 pieces ──
        EenieTextField(
          value: _d.title,
          onChanged: (v) => _update(_d.withTitle(v)),
          onTouched: () => setState(() => _touched.add('title')),
          semanticLabel: 'Decision',
          variant: FieldVariant.title,
          hint: 'e.g. Which laptop to buy?',
          maxLength: AppLimits.maxDecisionTitleLength,
          error: _touched.contains('title') ? step1.titleIssue?.message : null,
        ),
        ListHeading(title: 'Your options', rule: '2–6', count: _d.options.length, max: AppLimits.maxOptions),
        for (final (i, o) in _d.options.indexed)
          EenieTextField(
            key: ValueKey(o.id),
            value: o.name,
            onChanged: (v) => _update(_d.renameOption(o.id, v)),
            onTouched: () => setState(() => _touched.add(o.id)),
            semanticLabel: 'Option ${i + 1} name',
            hint: 'Option ${i + 1}',
            maxLength: AppLimits.maxNameLength,
            error: optionError(o.id),
            trailing: RemoveButton(
              itemLabel: o.name.trim().isEmpty ? 'option ${i + 1}' : o.name.trim(),
              onPressed: _d.canRemoveOption ? () => _update(_d.removeOption(o.id)) : null,
            ),
          ),
        AddRowButton(
          label: _d.canAddOption ? 'Add another option' : 'Maximum of ${AppLimits.maxOptions} options',
          onPressed: _d.canAddOption ? () => _update(_d.addOption()) : null,
        ),
        PrimaryButton(
          label: 'Next',
          onPressed: step1.canContinue ? () {} : null,
          helper: step1.helperMessage,
          helperIsError: !step1.isUntouched,
        ),

        // ── Step 2 pieces ──
        const StepIndicator(step: 2, label: 'Your criteria'),
        ListHeading(title: 'Your criteria', rule: '1–6', count: _d.criteria.length, max: AppLimits.maxCriteria),
        for (final (i, c) in _d.criteria.indexed)
          CriterionRow(
            key: ValueKey(c.id),
            index: i + 1,
            name: c.name,
            weight: c.weight,
            error: criterionError(c.id),
            onTouched: () => setState(() => _touched.add(c.id)),
            onNameChanged: (v) => _update(_d.renameCriterion(c.id, v)),
            onDecrease: _d.canDecreaseWeight(c.id) ? () => _update(_d.decreaseWeight(c.id)) : null,
            onIncrease: _d.canIncreaseWeight(c.id) ? () => _update(_d.increaseWeight(c.id)) : null,
            onRemove: _d.canRemoveCriterion ? () => _update(_d.removeCriterion(c.id)) : null,
          ),
        AddRowButton(
          label: 'Add criterion',
          onPressed: _d.canAddCriterion ? () => _update(_d.addCriterion()) : null,
        ),
        WeightTotalBox(validation: step2),
        PrimaryButton(label: 'Next', onPressed: step2.canContinue ? () {} : null, helper: step2.helperMessage),

        // ── Step 3 pieces ──
        const StepIndicator(step: 3, label: 'Rate your options'),
        CriterionHeaderCard(
          index: 1,
          total: _d.criteria.length,
          name: price.name,
          weight: price.weight,
          progressLabel: step3.progressLabel,
          complete: step3.canContinue,
        ),
        InfoBox.text(
          '1 = poor fit · 5 = great fit for you.\nFor Price, a cheaper option earns a higher rating.',
          leading: const TipIcon(),
        ),
        for (final o in _d.options)
          RatingCard(
            key: ValueKey('rate-${o.id}'),
            optionName: o.name.trim().isEmpty ? 'Unnamed option' : o.name.trim(),
            rating: _d.ratingFor(price.id, o.id),
            flagged: step3.ratedCount > 0 && _d.ratingFor(price.id, o.id) == null,
            onRate: (r) => _update(_d.setRating(price.id, o.id, r)),
          ),
        PrimaryButton(
          label: 'See results',
          onPressed: step3.canContinue ? () {} : null,
          helper: step3.helperMessage,
          helperIsError: step3.ratedCount > 0,
        ),

        // ── Results pieces ──
        const ScreenTitle('Here’s your ranking!'),
        const StatusNote(icon: Icons.check_circle_outline_rounded, text: 'Saved to your History'),
        if (ranking == null)
          InfoBox.text(
            'Rate Gaming laptop above to see the ranking update live.',
            leading: const TipIcon(),
            tone: InfoTone.warning,
          )
        else ...[
          for (final s in ranking.ranked)
            ResultCard(
              rank: s.rank,
              name: s.option.name,
              score: s.displayScore,
              highlighted: s.rank == 1,
              tag: s.isTied && s.rank == 1 ? 'Tie' : null,
              reason: Insights.cardReason(s),
            ),
          WhatStoodOutBox(text: Insights.resultsSummary(ranking), disclaimer: Insights.disclaimer),
          StackedBar(
            semanticLabel: 'Weights',
            segments: [
              for (final (i, c) in _d.criteria.indexed)
                BarSegment(value: c.weight.toDouble(), color: AppColors.criterionColors[i]),
            ],
          ),
        ],
        AccentButton(label: 'Adjust & Re-rank', icon: Icons.refresh_rounded, onPressed: () {}),
        OutlinePillButton(label: 'View Decision Details', icon: Icons.bar_chart_rounded, onPressed: () {}),
        const AdjustBanner(
          title: 'Adjusting “Which laptop to buy?”',
          message: 'Your options, weights and ratings are kept. Leaving now keeps your original result.',
        ),

        // ── Home, History and dialogs ──
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            StarMascot(size: 62),
            StarMascot(size: 62, sleeping: true),
            Sparkle(size: 36, color: AppColors.pink),
            Sparkle(size: 36, color: AppColors.cloudYellow),
          ],
        ),
        HeroButton(label: 'Start a new decision', onPressed: () {}),
        OutlinePillButton(
          label: 'Try “Leave” dialog',
          icon: Icons.logout_rounded,
          onPressed: () => showLeaveDecisionDialog(context),
        ),
        OutlinePillButton(
          label: 'Try “Delete” dialog',
          icon: Icons.delete_outline_rounded,
          iconColor: AppColors.pink,
          onPressed: () => showDeleteDecisionDialog(context, decisionTitle: _d.title),
        ),
        const Text(
          'Tip: clear an option name and tap elsewhere to see the error state.',
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

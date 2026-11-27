import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/insights.dart';
import '../logic/scoring.dart';
import '../state/decision_flow.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/buttons.dart';
import '../widgets/decorations.dart';
import '../widgets/feedback.dart';
import '../widgets/rating_widgets.dart';
import '../widgets/result_widgets.dart';
import '../widgets/screen_layout.dart';
import 'flow_navigation.dart';

/// Decision Details (design/mockups/Details.html).
class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, this.result, this.fromSummary = false});

  /// The ranking to show. Null means the one just computed in the 3-step flow.
  final RankingResult? result;

  /// Opened from a saved decision's Summary (the bottom button then reads
  /// "Back to summary"); otherwise it reads "Back to results".
  final bool fromSummary;

  @override
  Widget build(BuildContext context) {
    final result = this.result ?? context.watch<DecisionFlow>().result;
    if (result == null) {
      return EenieScreen(
        onBack: () => Navigator.of(context).pop(),
        onHome: () => goHome(context),
        children: const [
          ScreenTitle('Decision details'),
          StatusNote(icon: Icons.info_outline_rounded, text: 'No result yet'),
        ],
      );
    }
    final criteria = result.decision.criteria;
    const colors = AppColors.criterionColors;
    final prioritiesLabel = [for (final c in criteria) '${c.name} ${c.weight} percent'].join(', ');

    return EenieScreen(
      onBack: () => Navigator.of(context).pop(),
      onHome: () => goHome(context),
      children: [
        ScreenTitle('Decision details', subtitle: result.decision.title),

        // Your priorities
        _Panel(
          background: AppColors.white,
          border: AppColors.lavenderLine,
          borderWidth: 2.5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _PanelHeading('Your priorities'),
              const SizedBox(height: 14),
              StackedBar(
                height: 18,
                semanticLabel: 'Priorities: $prioritiesLabel',
                segments: [
                  for (final (i, c) in criteria.indexed) BarSegment(value: c.weight.toDouble(), color: colors[i]),
                ],
              ),
              const SizedBox(height: 14),
              for (final (i, c) in criteria.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                  child: Row(
                    children: [
                      _Swatch(colors[i], size: 14),
                      const SizedBox(width: 10),
                      Expanded(child: Text(c.name, style: AppTextStyles.bodySmall.copyWith(fontSize: 15))),
                      Text('${c.weight}%', style: AppTextStyles.bodySmall.copyWith(fontSize: 15)),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // How the score works
        _Panel(
          background: AppColors.lavender,
          border: AppColors.lavenderBorder,
          borderWidth: AppDimens.borderThin,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.lightbulb_outline_rounded, size: 22, color: AppColors.purple),
                  SizedBox(width: 8),
                  Expanded(child: _PanelHeading('How the score works')),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Each rating (1–5) is scaled by how important that criterion is to you, '
                'then the points are added up into a match score out of 100.',
                style: AppTextStyles.bodySmall.copyWith(fontSize: 14.5, height: 1.5),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
                child: Text('points = rating ÷ 5 × weight', style: AppTextStyles.bodySmall.copyWith(fontSize: 13.5)),
              ),
            ],
          ),
        ),

        // Score breakdown
        Semantics(
          header: true,
          child: const Padding(
            padding: EdgeInsets.only(left: 4, top: 6),
            child: Text('Score breakdown', style: AppTextStyles.sectionHeading),
          ),
        ),
        for (final s in result.ranked) _BreakdownCard(score: s, colors: colors),

        // What stood out
        _Panel(
          background: AppColors.pinkTint,
          border: AppColors.pinkTintBorder,
          borderWidth: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Sparkle(size: 24, outline: AppColors.darkPurple),
                  SizedBox(width: 10),
                  Expanded(child: _PanelHeading('What stood out')),
                ],
              ),
              const SizedBox(height: 10),
              for (final line in Insights.detailsHighlights(result))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: AppTextStyles.bodySmall.copyWith(fontSize: 14.5)),
                      Expanded(child: Text(line, style: AppTextStyles.bodySmall.copyWith(fontSize: 14.5))),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                'These scores reflect the weights and ratings you entered. '
                'Change them anytime to see a different view.',
                style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),

        PrimaryButton(
          label: fromSummary ? 'Back to summary' : 'Back to results',
          showArrow: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.background, required this.border, required this.borderWidth, required this.child});

  final Color background;
  final Color border;
  final double borderWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          border: Border.all(color: border, width: borderWidth),
        ),
        child: child,
      );
}

class _PanelHeading extends StatelessWidget {
  const _PanelHeading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: AppTextStyles.sectionHeading.copyWith(fontSize: 18)));
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size < 12 ? 3 : 4)),
        ),
      );
}

/// One option: rank badge, "78 / 100", points bar and the Criterion | Your rating | Points table.
class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.score, required this.colors});

  final OptionScore score;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final top = score.rank == 1;
    final header = AppTextStyles.caption.copyWith(fontSize: 12);
    final cell = AppTextStyles.bodySmall.copyWith(fontSize: 14.5);
    final barLabel = 'Score made of ${[
      for (final c in score.contributions) '${c.criterion.name} ${Insights.formatPoints(c.points)} points'
    ].join(', ')}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: top ? AppColors.pinkTint : AppColors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: top ? AppColors.pinkCardBorder : AppColors.lavenderLine, width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            label: 'Rank ${score.rank}. ${score.option.name}, ${score.displayScore} out of 100.',
            excludeSemantics: true,
            child: Row(
              children: [
                RankBadge(rank: score.rank, size: 36),
                const SizedBox(width: 12),
                Expanded(child: Text(score.option.name, style: AppTextStyles.input.copyWith(fontSize: 18))),
                Text.rich(
                  TextSpan(
                    text: '${score.displayScore}',
                    style: AppTextStyles.score,
                    children: [TextSpan(text: ' / 100', style: AppTextStyles.bodySmall.copyWith(fontSize: 13))],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          StackedBar(
            semanticLabel: barLabel,
            segments: [
              for (final (i, c) in score.contributions.indexed) BarSegment(value: c.points, color: colors[i]),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(flex: 5, child: Text('Criterion', style: header)),
              Expanded(flex: 4, child: Text('Your rating', style: header)),
              Expanded(flex: 2, child: Text('Points', style: header, textAlign: TextAlign.end)),
            ],
          ),
          for (final (i, c) in score.contributions.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Row(
                      children: [
                        _Swatch(colors[i], size: 10),
                        const SizedBox(width: 8),
                        Expanded(child: Text(c.criterion.name, style: cell)),
                      ],
                    ),
                  ),
                  Expanded(flex: 4, child: Align(alignment: Alignment.centerLeft, child: RatingDots(rating: c.rating))),
                  Expanded(
                    flex: 2,
                    child: Text('+${Insights.formatPoints(c.points)}', style: cell, textAlign: TextAlign.end),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

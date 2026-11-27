import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/history_text.dart';
import '../state/history_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/buttons.dart';
import '../widgets/decorations.dart';
import '../widgets/dialogs.dart';
import '../widgets/result_widgets.dart';
import '../widgets/screen_layout.dart';
import 'details_screen.dart';
import 'flow_navigation.dart';

/// A saved decision (design/mockups/Summary.html). View-only: it offers
/// Decision Details and Delete, nothing else.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.decisionId});

  final String decisionId;

  @override
  Widget build(BuildContext context) {
    final entry = context.watch<HistoryState>().byId(decisionId);
    if (entry == null) {
      // Already deleted (the screen is being closed).
      return const EenieScreen(children: []);
    }
    final d = entry.decision;
    final result = entry.ranking;
    const colors = AppColors.criterionColors;

    return EenieScreen(
      onBack: () => Navigator.of(context).pop(),
      onHome: () => goHome(context),
      children: [
        Column(
          children: [
            Semantics(
              header: true,
              child: Text(d.title, style: AppTextStyles.screenTitle, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.schedule_rounded, size: 17, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(HistoryText.decidedOn(d), style: AppTextStyles.caption.copyWith(fontSize: 13.5)),
                ),
              ],
            ),
          ],
        ),

        // Top match (or tie)
        Semantics(
          container: true,
          label: '${HistoryText.summaryCardLabel(result)}: ${HistoryText.summaryCardNames(result)}, '
              '${result.winners.first.displayScore} percent',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.pinkCard,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.pinkCardBorder, width: 3),
            ),
            child: Row(
              children: [
                const Sparkle(size: 44, color: AppColors.cloudYellow, outline: AppColors.darkPurple),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(HistoryText.summaryCardLabel(result), style: AppTextStyles.caption.copyWith(color: AppColors.text)),
                      const SizedBox(height: 4),
                      Text(
                        HistoryText.summaryCardNames(result),
                        style: AppTextStyles.featureName.copyWith(color: AppColors.text, fontSize: 24),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text('${result.winners.first.displayScore}%', style: AppTextStyles.score.copyWith(fontSize: 22)),
              ],
            ),
          ),
        ),

        const _Heading('Full ranking'),
        Column(
          children: [
            for (final (i, s) in result.ranked.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                child: Semantics(
                  container: true,
                  label: 'Rank ${s.rank}. ${s.option.name}, ${s.displayScore} percent',
                  excludeSemantics: true,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 54),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.lavender,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.lavenderBorder, width: AppDimens.borderThin),
                    ),
                    child: Row(
                      children: [
                        RankBadge(rank: s.rank, size: 32),
                        const SizedBox(width: 12),
                        Expanded(child: Text(s.option.name, style: AppTextStyles.body)),
                        Text('${s.displayScore}%', style: AppTextStyles.body),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),

        const _Heading('Your priorities'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, c) in d.criteria.indexed)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.lavenderLine, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: colors[i], borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: Text('${c.name} ${c.weight}%', style: AppTextStyles.bodySmall.copyWith(fontSize: 14))),
                  ],
                ),
              ),
          ],
        ),

        OutlinePillButton(
          label: 'View Decision Details',
          icon: Icons.bar_chart_rounded,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => DetailsScreen(result: result, fromSummary: true)),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: () => _delete(context, d.id, d.title),
            icon: const Icon(Icons.delete_outline_rounded, size: 22, color: AppColors.pink),
            label: Text(
              'Delete this decision',
              style: AppTextStyles.body.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: AppColors.darkPurple,
                decorationThickness: 1.5,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.text,
              minimumSize: const Size(48, 48),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, String id, String title) async {
    final history = context.read<HistoryState>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDeleteDecisionDialog(context, decisionTitle: title);
    if (!confirmed) return;
    final deleted = await history.delete(id);
    if (!deleted) return;
    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Decision deleted')));
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Semantics(header: true, child: Text(text, style: AppTextStyles.subtitle)),
      );
}

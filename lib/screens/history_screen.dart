import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/history_text.dart';
import '../state/history_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/buttons.dart';
import '../widgets/decorations.dart';
import '../widgets/screen_layout.dart';
import '../widgets/stagger_in.dart';
import 'flow_navigation.dart';
import 'summary_screen.dart';

/// History tab: the saved decisions (design/mockups/History.html), or the
/// empty state (HistoryEmpty.html) when there are none.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.navigationBar, this.now});

  /// The bottom navigation bar, owned by the tab shell.
  final Widget navigationBar;

  /// The current time; only tests pass this (to fix the week boundary).
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<HistoryState>().entries;

    if (entries.isEmpty) {
      return EenieScreen(
        bottomNavigationBar: navigationBar,
        showClouds: false,
        children: const [
          ScreenTitle('Your decisions'),
          SizedBox(height: 18),
          Center(child: SleepingStarOnCloud()),
          HistoryEmptyText(),
          _StartButton(),
        ],
      );
    }

    final groups = HistoryText.groupByWeek(entries, (e) => e.decision.updatedAt, now ?? DateTime.now());
    // Title, section labels and cards reveal top to bottom, in this order.
    var order = 0;
    Widget reveal(Widget child, [Object? key]) => StaggerIn(key: key == null ? null : ValueKey(key), index: order++, child: child);
    return EenieScreen(
      bottomNavigationBar: navigationBar,
      showClouds: false,
      gap: 12,
      children: [
        reveal(const ScreenTitle('Your decisions', subtitle: 'Look back at what you compared.')),
        if (groups.thisWeek.isNotEmpty) ...[
          reveal(const _SectionLabel('THIS WEEK')),
          for (final e in groups.thisWeek) reveal(_HistoryCard(entry: e), e.decision.id),
        ],
        if (groups.earlier.isNotEmpty) ...[
          reveal(const _SectionLabel('EARLIER')),
          for (final e in groups.earlier) reveal(_HistoryCard(entry: e), e.decision.id),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 6, top: 8),
        child: Semantics(
          header: true,
          child: Text(text, style: AppTextStyles.caption.copyWith(letterSpacing: 1)),
        ),
      );
}

/// One saved decision: title, "Nov 24 · 3 options", the top-match chip and a chevron.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final d = entry.decision;
    final subtitle = HistoryText.cardSubtitle(d);
    final chip = HistoryText.topMatchChip(entry.ranking);

    return Semantics(
      button: true,
      label: '${d.title}. $subtitle. $chip.',
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: const BorderSide(color: AppColors.lavenderLine, width: 2.5),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusCard)),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => SummaryScreen(decisionId: d.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.title,
                        style: AppTextStyles.input.copyWith(fontSize: 17.5),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(subtitle, style: AppTextStyles.caption),
                      const SizedBox(height: 6),
                      _Chip(text: chip),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.chevron_right_rounded, size: 30, color: AppColors.purple),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pink "Top match: …" chip. May wrap to two lines, then ends with an ellipsis.
class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
      decoration: BoxDecoration(color: AppColors.pinkTint, borderRadius: BorderRadius.circular(18)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Sparkle(size: 18, color: AppColors.yellow, outline: AppColors.darkPurple),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// "No decisions yet" and its explanation.
class HistoryEmptyText extends StatelessWidget {
  const HistoryEmptyText({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            'No decisions yet',
            style: AppTextStyles.screenTitle.copyWith(color: AppColors.purple),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'When you finish a decision, it’ll be saved here so you can look back anytime.',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton();

  @override
  Widget build(BuildContext context) =>
      HeroButton(label: 'Start a new decision', onPressed: () => startNewDecision(context));
}

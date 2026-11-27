import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'feedback.dart';

/// Gold / silver / bronze circle with the rank number.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, this.size = 44});

  final int rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (fill, border, textColor) = switch (rank) {
      1 => (AppColors.rank1, AppColors.rank1Border, AppColors.darkPurple),
      2 => (AppColors.rank2, AppColors.rank2Border, AppColors.darkPurple),
      3 => (AppColors.rank3, AppColors.rank3Border, AppColors.white),
      _ => (AppColors.lavender, AppColors.lavenderBorder, AppColors.darkPurple),
    };
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: Border.all(color: border, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x403D365C), offset: Offset(0, 3))],
        ),
        child: Text('$rank', style: AppTextStyles.input.copyWith(fontSize: size * 0.48, color: textColor)),
      ),
    );
  }
}

/// One ranked option on Results: badge, name, score, bar and reason line.
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.rank,
    required this.name,
    required this.score,
    required this.highlighted,
    this.reason,
    this.tag,
  });

  final int rank;
  final String name;

  /// 0–100.
  final int score;

  /// Pink style for first place (all tied first places are highlighted).
  final bool highlighted;

  /// "Strongest on Design (+30)".
  final String? reason;

  /// Small white tag next to the name, e.g. "Tie".
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final bg = highlighted ? AppColors.pinkCard : AppColors.lavender;
    final border = highlighted ? AppColors.pinkCardBorder : AppColors.lavenderBorder;
    final barColor = highlighted ? AppColors.pink : AppColors.purple;
    final track = highlighted ? const Color(0xB3FFFFFF) : AppColors.white;

    return Semantics(
      container: true,
      label: 'Rank $rank${tag != null ? ', $tag' : ''}. $name, $score percent match.'
          '${reason != null ? ' $reason.' : ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          border: Border.all(color: border, width: AppDimens.borderStrong),
        ),
        child: Row(
          children: [
            RankBadge(rank: rank),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(child: Text(name, style: AppTextStyles.input.copyWith(fontSize: 19))),
                            if (tag != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration:
                                    BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(999)),
                                child: Text(tag!,
                                    style: AppTextStyles.caption.copyWith(color: AppColors.text, fontSize: 12)),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('$score%', style: AppTextStyles.score),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ProgressBar(fraction: score / 100, color: barColor, trackColor: track),
                  if (reason != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.check_rounded, size: 15, color: AppColors.darkPurple),
                        const SizedBox(width: 6),
                        Expanded(child: Text(reason!, style: AppTextStyles.caption.copyWith(color: AppColors.text))),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One coloured part of a [StackedBar].
class BarSegment {
  const BarSegment({required this.value, required this.color});

  /// Share out of 100 (weight or points).
  final double value;
  final Color color;
}

/// Horizontal bar split into coloured parts (weights; points per criterion).
/// Always shown next to a text legend, so colour is never the only cue.
class StackedBar extends StatelessWidget {
  const StackedBar({super.key, required this.segments, required this.semanticLabel, this.height = 14});

  final List<BarSegment> segments;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final parts = [for (final s in segments) if (s.value > 0) s];
    final total = parts.fold<double>(0, (sum, s) => sum + s.value);
    final empty = (100 - total).clamp(0, 100).toDouble();
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              for (var i = 0; i < parts.length; i++) ...[
                if (i > 0) const SizedBox(width: 2),
                Expanded(flex: (parts[i].value * 10).round(), child: ColoredBox(color: parts[i].color)),
              ],
              if (empty >= 0.1) Expanded(flex: (empty * 10).round(), child: const ColoredBox(color: AppColors.lavender)),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/app_limits.dart';
import '../core/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'press_scale.dart';

/// Step 3 card for one option: name, "3 / 5" or "Not rated yet", and five
/// 48dp rating buttons. Nothing is pre-selected.
class RatingCard extends StatelessWidget {
  const RatingCard({
    super.key,
    required this.optionName,
    required this.rating,
    required this.onRate,
    this.flagged = false,
  });

  final String optionName;

  /// 1–5, or null when not rated yet.
  final int? rating;
  final ValueChanged<int> onRate;

  /// Pink highlight for the option still to rate (incomplete state).
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    final rated = rating != null;
    final Color bg = flagged ? AppColors.errorTint : AppColors.white;
    final Border border = flagged
        ? Border.all(color: AppColors.pink, width: AppDimens.borderStrong)
        : Border.all(color: rated ? AppColors.lavenderLine : AppColors.lavenderBorder, width: AppDimens.borderField);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppDimens.radiusCard), border: border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(optionName, style: AppTextStyles.input)),
              if (rated)
                Text('$rating / ${AppLimits.maxRating}', style: AppTextStyles.caption)
              else
                _Chip(text: 'Not rated yet', borderColor: flagged ? AppColors.pink : AppColors.lavenderBorder),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var value = AppLimits.minRating; value <= AppLimits.maxRating; value++)
                _RatingButton(
                  value: value,
                  selected: value == rating,
                  optionName: optionName,
                  onTap: () => onRate(value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({required this.value, required this.selected, required this.optionName, required this.onTap});

  final int value;
  final bool selected;
  final String optionName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Rate $optionName $value out of ${AppLimits.maxRating}',
      excludeSemantics: true,
      child: PressScale(
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.short),
          curve: Motion.inPlace,
          decoration: ShapeDecoration(
            color: selected ? AppColors.purple : AppColors.white,
            shape: CircleBorder(
              side: BorderSide(color: selected ? AppColors.purple : AppColors.lavenderBorder, width: 2),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox.square(
                dimension: AppDimens.ratingButtonSize,
                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: Motion.of(context, Motion.short),
                    curve: Motion.inPlace,
                    style: AppTextStyles.input.copyWith(color: selected ? AppColors.white : AppColors.textMuted),
                    child: Text('$value'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.borderColor, this.fill = AppColors.white});

  final String text;
  final Color borderColor;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor, width: AppDimens.borderThin),
      ),
      child: Text(text, style: AppTextStyles.caption.copyWith(color: AppColors.text, fontSize: 12.5)),
    );
  }
}

/// Step 3 lavender card: "Criterion 1 of 3", name, importance, progress.
class CriterionHeaderCard extends StatelessWidget {
  const CriterionHeaderCard({
    super.key,
    required this.index,
    required this.total,
    required this.name,
    required this.weight,
    required this.progressLabel,
    required this.complete,
    this.isNew = false,
  });

  /// 1-based.
  final int index;
  final int total;
  final String name;
  final int weight;

  /// e.g. "2 of 3 options rated".
  final String progressLabel;
  final bool complete;

  /// Shows a yellow "New" tag (Adjust & Re-rank).
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.lavenderBorder, width: AppDimens.borderThin),
      ),
      child: Column(
        children: [
          Text('Criterion $index of $total', style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Semantics(header: true, child: Text(name, style: AppTextStyles.featureName)),
              if (isNew) const _Chip(text: 'New', borderColor: AppColors.yellow, fill: AppColors.yellow),
              _Chip(text: '$weight% importance', borderColor: AppColors.lavenderBorder),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= total; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == index ? 26 : 14,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < index ? AppColors.purple : (i == index ? AppColors.pink : AppColors.white),
                      borderRadius: BorderRadius.circular(3),
                      border: i > index ? Border.all(color: AppColors.lavenderBorder) : null,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  complete ? Icons.check_circle_outline_rounded : Icons.schedule_rounded,
                  size: 16,
                  color: complete ? AppColors.purple : AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                Text(progressLabel, style: AppTextStyles.helper),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small filled dots showing a rating on the Details screen (●●●○○).
class RatingDots extends StatelessWidget {
  const RatingDots({super.key, required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$rating out of ${AppLimits.maxRating}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < AppLimits.maxRating; i++)
            Container(
              margin: const EdgeInsets.only(right: 3),
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < rating ? AppColors.purple : AppColors.lavender,
              ),
            ),
        ],
      ),
    );
  }
}

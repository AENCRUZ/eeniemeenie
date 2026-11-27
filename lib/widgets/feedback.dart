import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../logic/validation.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'decorations.dart';

/// The line under a disabled Next button ("Rate Gaming laptop to continue.").
/// Announced by TalkBack whenever it changes.
class HelperLine extends StatelessWidget {
  const HelperLine(this.text, {super.key, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              isError ? Icons.error_outline_rounded : Icons.lightbulb_outline_rounded,
              size: 17,
              color: isError ? AppColors.pink : AppColors.purple,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: AppTextStyles.helper, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

/// Error message under a field: pink alert icon + dark text (never colour alone).
class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(left: 14, top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.pink),
            const SizedBox(width: 8),
            Expanded(child: Text(message, style: AppTextStyles.helper)),
          ],
        ),
      ),
    );
  }
}

/// Colour schemes for [InfoBox].
enum InfoTone {
  /// Pink tint: tips, "What stood out", "100% – ready".
  pink(AppColors.pinkTint, AppColors.pinkTintBorder),

  /// Soft yellow: "20% left to assign", Adjust & Re-rank banner.
  warning(AppColors.warningTint, AppColors.yellow),

  /// Error tint with pink border: "10% over".
  error(AppColors.errorTint, AppColors.pink),

  /// Lavender: "How the score works".
  lavender(AppColors.lavender, AppColors.lavenderBorder);

  const InfoTone(this.background, this.border);
  final Color background;
  final Color border;
}

/// Rounded box with an icon on the left. Used for tips and status messages.
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, required this.leading, required this.child, this.tone = InfoTone.pink, this.trailing});

  final Widget leading;
  final Widget child;
  final Widget? trailing;
  final InfoTone tone;

  /// Shortcut for a box with plain text.
  factory InfoBox.text(String text, {Key? key, required Widget leading, InfoTone tone = InfoTone.pink}) =>
      InfoBox(key: key, leading: leading, tone: tone, child: Text(text, style: AppTextStyles.bodySmall));

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.of(context, Motion.medium),
      curve: Motion.inPlace,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusInfo),
        border: Border.all(color: tone.border, width: 2),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(child: child),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}

/// The tip lightbulb (yellow-filled) used in info boxes.
class TipIcon extends StatelessWidget {
  const TipIcon({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.lightbulb_rounded, size: size, color: const Color(0xFFF8D25F)),
            Icon(Icons.lightbulb_outline_rounded, size: size, color: AppColors.darkPurple),
          ],
        ),
      );
}

/// Step 2 total box: message, total and a progress bar, in three states.
class WeightTotalBox extends StatelessWidget {
  const WeightTotalBox({super.key, required this.validation});

  final Step2Validation validation;

  @override
  Widget build(BuildContext context) {
    final status = validation.weightStatus;
    final (tone, icon, barColor) = switch (status) {
      WeightStatus.exact => (
          InfoTone.pink,
          const Icon(Icons.check_circle_outline_rounded, color: AppColors.purple, size: 28),
          AppColors.purple,
        ),
      WeightStatus.under => (InfoTone.warning, const TipIcon(size: 28), AppColors.yellow),
      WeightStatus.over => (
          InfoTone.error,
          const Icon(Icons.error_outline_rounded, color: AppColors.pink, size: 28),
          AppColors.pink,
        ),
    };
    final total = validation.total;
    final totalStyle = status == WeightStatus.exact
        ? AppTextStyles.input.copyWith(fontSize: 22)
        : AppTextStyles.score.copyWith(fontSize: 22, color: status == WeightStatus.over ? AppColors.pink : null);

    return Semantics(
      liveRegion: true,
      label: 'Total weight $total percent. ${validation.totalMessage.replaceAll('\n', ' ')}',
      excludeSemantics: true,
      child: InfoBox(
        tone: tone,
        leading: icon,
        trailing: Text('$total%', style: totalStyle),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(validation.totalMessage, style: AppTextStyles.bodySmall),
            const SizedBox(height: 10),
            ProgressBar(fraction: (total / 100).clamp(0, 1).toDouble(), color: barColor, height: 8),
          ],
        ),
      ),
    );
  }
}

/// Rounded progress bar (score bars, weight total).
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.fraction,
    required this.color,
    this.trackColor = AppColors.white,
    this.height = 10,
  });

  final double fraction;
  final Color color;
  final Color trackColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: trackColor)),
              FractionallySizedBox(
                widthFactor: fraction.clamp(0, 1).toDouble(),
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small centred status line: "✓ Saved to your History".
class StatusNote extends StatelessWidget {
  const StatusNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: AppColors.purple),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: AppTextStyles.caption)),
        ],
      ),
    );
  }
}

/// Results "What stood out" box with the decision-support disclaimer.
class WhatStoodOutBox extends StatelessWidget {
  const WhatStoodOutBox({super.key, required this.text, required this.disclaimer});

  final String text;
  final String disclaimer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.pinkTint,
        borderRadius: BorderRadius.circular(AppDimens.radiusInfo),
        border: Border.all(color: AppColors.pinkTintBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: const Row(
              children: [
                Sparkle(size: 24, outline: AppColors.darkPurple),
                SizedBox(width: 8),
                Text('What stood out', style: AppTextStyles.subtitle),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(text, style: AppTextStyles.bodySmall),
          const SizedBox(height: 6),
          Text(disclaimer, style: AppTextStyles.caption.copyWith(fontSize: 12.5)),
        ],
      ),
    );
  }
}

/// Yellow banner at the top of Adjust & Re-rank screens.
class AdjustBanner extends StatelessWidget {
  const AdjustBanner({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: InfoBox(
        tone: InfoTone.warning,
        leading: const Icon(Icons.refresh_rounded, color: AppColors.darkPurple, size: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.bodySmall.copyWith(fontSize: 15)),
            Text(message, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    );
  }
}

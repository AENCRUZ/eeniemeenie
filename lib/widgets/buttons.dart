import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'feedback.dart';
import 'press_scale.dart';

/// Purple pill used for "Next", "See results", "Back to results".
///
/// Pass a null [onPressed] to disable it. When disabled, always pass a
/// [helper] that says why – it is shown underneath and read by TalkBack.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.showArrow = true,
    this.helper,
    this.helperIsError = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;
  final String? helper;

  /// Pink alert icon instead of the lightbulb (e.g. "Fix 3 fields to continue.").
  final bool helperIsError;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PressScale(
          enabled: onPressed != null,
          child: FilledButton(
            onPressed: onPressed,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, textAlign: TextAlign.center)),
                if (showArrow) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.arrow_forward_rounded, size: 24),
                ],
              ],
            ),
          ),
        ),
        // The helper line fades (and the space eases open or shut) when it
        // appears, changes or goes away, instead of snapping.
        AnimatedSize(
          duration: Motion.of(context, Motion.medium),
          curve: Motion.inPlace,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: Motion.of(context, Motion.medium),
            child: helper == null
                ? const SizedBox(width: double.infinity, key: ValueKey('no-helper'))
                : Padding(
                    key: ValueKey('$helperIsError|$helper'),
                    padding: const EdgeInsets.only(top: 10),
                    child: HelperLine(helper!, isError: helperIsError),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Big yellow pill on Home and the History empty state: "Start a new decision →".
class HeroButton extends StatelessWidget {
  const HeroButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(child: _ShadowPill(
      shadowColor: AppColors.rank1Border,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.yellow,
          foregroundColor: AppColors.darkPurple,
          minimumSize: const Size(272, AppDimens.heroButtonHeight),
          textStyle: AppTextStyles.button.copyWith(fontSize: 18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, textAlign: TextAlign.center)),
            const SizedBox(width: 14),
            const Icon(Icons.arrow_forward_rounded, size: 26),
          ],
        ),
      ),
    ));
  }
}

/// Yellow pill with an icon: "Adjust & Re-rank".
class AccentButton extends StatelessWidget {
  const AccentButton({super.key, required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(child: _ShadowPill(
      shadowColor: const Color(0x59C97828),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.yellow,
          foregroundColor: AppColors.darkPurple,
          minimumSize: const Size(292, AppDimens.secondaryButtonHeight),
          textStyle: AppTextStyles.button,
        ),
      ),
    ));
  }
}

/// White pill with a coloured outline: "View Decision Details", dialog actions.
class OutlinePillButton extends StatelessWidget {
  const OutlinePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconColor = AppColors.darkPurple,
    this.borderColor = AppColors.purple,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color iconColor;
  final Color borderColor;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      side: BorderSide(color: borderColor, width: AppDimens.borderStrong),
      minimumSize: Size(fullWidth ? double.infinity : 292, AppDimens.secondaryButtonHeight),
    );
    final button = icon == null
        ? OutlinedButton(onPressed: onPressed, style: style, child: Text(label))
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 22, color: iconColor),
            label: Text(label),
          );
    final pressable = PressScale(child: button);
    return fullWidth ? pressable : Center(child: pressable);
  }
}

/// "+ Add another option" / "+ Add criterion".
///
/// When [onPressed] is null the button turns dashed and grey, which is how the
/// design shows that the maximum has been reached.
class AddRowButton extends StatelessWidget {
  const AddRowButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(Icons.add_rounded, size: 26, color: enabled ? AppColors.purple : AppColors.disabled),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, AppDimens.fieldMinHeight),
        foregroundColor: AppColors.text,
        disabledForegroundColor: AppColors.textMuted,
        backgroundColor: enabled ? AppColors.white : AppColors.disabledSurface,
        side: enabled
            ? const BorderSide(color: AppColors.purple, width: AppDimens.borderStrong)
            : BorderSide.none,
        textStyle: AppTextStyles.input,
      ),
    );
    if (enabled) return PressScale(child: button);
    return CustomPaint(
      foregroundPainter: _DashedPillPainter(color: AppColors.disabled),
      child: button,
    );
  }
}

/// Adds a soft solid "shadow" under a pill, like the mockups' raised buttons.
class _ShadowPill extends StatelessWidget {
  const _ShadowPill({required this.child, required this.shadowColor});

  final Widget child;
  final Color shadowColor;

  @override
  Widget build(BuildContext context) {
    // The pill and its shadow shrink together, so no gap opens up while pressed.
    return PressScale(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          shadows: [BoxShadow(color: shadowColor, offset: const Offset(0, 5))],
        ),
        child: child,
      ),
    );
  }
}

class _DashedPillPainter extends CustomPainter {
  _DashedPillPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppDimens.borderStrong;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect.deflate(stroke / 2), Radius.circular(size.height / 2));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      for (double d = 0; d < metric.length; d += 14) {
        canvas.drawPath(metric.extractPath(d, d + 8), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter old) => old.color != color;
}

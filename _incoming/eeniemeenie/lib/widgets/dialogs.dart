import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'buttons.dart';

/// The rounded EenieMeenie confirmation dialog.
///
/// The safe choice ([stayLabel]) is the filled purple button and the first
/// one TalkBack reaches; the risky choice ([confirmLabel]) is outlined in pink.
/// Returns true only when the user picks [confirmLabel].
Future<bool> showEenieConfirmDialog(
  BuildContext context, {
  required IconData icon,
  required Color iconColor,
  required Color iconBackground,
  required String title,
  required String message,
  required String stayLabel,
  required String confirmLabel,
  required IconData confirmIcon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x9E3D365C),
    builder: (context) => Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusDialog)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(shape: BoxShape.circle, color: iconBackground),
                child: Icon(icon, size: 34, color: iconColor),
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(title, style: AppTextStyles.screenTitle.copyWith(fontSize: 21), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 14),
            Text(message, style: AppTextStyles.body.copyWith(fontSize: 15.5), textAlign: TextAlign.center),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppDimens.secondaryButtonHeight),
                  textStyle: AppTextStyles.button.copyWith(fontSize: 18),
                ),
                child: Text(stayLabel),
              ),
            ),
            const SizedBox(height: 14),
            OutlinePillButton(
              label: confirmLabel,
              icon: confirmIcon,
              iconColor: AppColors.pink,
              borderColor: AppColors.pink,
              fullWidth: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// "Leave this decision?" – Back, Home or system Back during Steps 1–3.
Future<bool> showLeaveDecisionDialog(BuildContext context) => showEenieConfirmDialog(
      context,
      icon: Icons.logout_rounded,
      iconColor: AppColors.purple,
      iconBackground: AppColors.lavender,
      title: 'Leave this decision?',
      message: 'You haven’t finished yet. If you leave now, your options, criteria and ratings won’t be saved.',
      stayLabel: 'Keep editing',
      confirmLabel: 'Leave without saving',
      confirmIcon: Icons.logout_rounded,
    );

/// "Delete this decision?" – from a saved decision in History.
Future<bool> showDeleteDecisionDialog(BuildContext context, {required String decisionTitle}) =>
    showEenieConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      iconColor: AppColors.pink,
      iconBackground: AppColors.pinkTint,
      title: 'Delete this decision?',
      message: '“$decisionTitle” will be removed from your History. This can’t be undone.',
      stayLabel: 'Keep it',
      confirmLabel: 'Delete',
      confirmIcon: Icons.delete_outline_rounded,
    );

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text_styles.dart';
import 'app_transitions.dart';

/// The single Material theme for EenieMeenie.
///
/// Built-in Material widgets (buttons, text fields, snackbars) pick up the
/// brand look from here, so screens rarely need to style them by hand.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.purple,
      onPrimary: AppColors.white,
      secondary: AppColors.yellow,
      onSecondary: AppColors.darkPurple,
      tertiary: AppColors.pink,
      onTertiary: AppColors.white,
      error: AppColors.pink,
      onError: AppColors.white,
      surface: AppColors.background,
      onSurface: AppColors.text,
      outline: AppColors.lavenderLine,
    );

    OutlineInputBorder fieldBorder(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusField),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppFonts.body,
      scaffoldBackgroundColor: AppColors.darkPurple,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
        },
      ),

      textTheme: const TextTheme(
        displayLarge: AppTextStyles.hero,
        displayMedium: AppTextStyles.logoLarge,
        headlineMedium: AppTextStyles.featureName,
        headlineSmall: AppTextStyles.screenTitle,
        titleLarge: AppTextStyles.sectionHeading,
        titleMedium: AppTextStyles.subtitle,
        bodyLarge: AppTextStyles.input,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.bodySmall,
        labelLarge: AppTextStyles.button,
        labelMedium: AppTextStyles.helper,
        labelSmall: AppTextStyles.caption,
      ),

      // Primary action ("Next", "See results"): purple pill.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.purple,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.lavender,
          disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size(160, AppDimens.primaryButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 44),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.buttonLarge,
          elevation: 0,
        ),
      ),

      // Secondary action ("View Decision Details"): white pill, purple outline.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.text,
          minimumSize: const Size(200, AppDimens.secondaryButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.purple, width: AppDimens.borderStrong),
          textStyle: AppTextStyles.button,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.text,
          minimumSize: const Size(AppDimens.minTouchTarget, AppDimens.minTouchTarget),
          textStyle: AppTextStyles.button,
        ),
      ),

      // Text fields: white, rounded, lavender outline; pink border on error.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        constraints: const BoxConstraints(minHeight: AppDimens.fieldMinHeight),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        hintStyle: AppTextStyles.input.copyWith(color: AppColors.textMuted),
        errorStyle: AppTextStyles.helper,
        errorMaxLines: 2,
        border: fieldBorder(AppColors.lavenderLine, AppDimens.borderField),
        enabledBorder: fieldBorder(AppColors.lavenderLine, AppDimens.borderField),
        focusedBorder: fieldBorder(AppColors.purple, AppDimens.borderStrong),
        errorBorder: fieldBorder(AppColors.pink, AppDimens.borderStrong),
        focusedErrorBorder: fieldBorder(AppColors.pink, AppDimens.borderStrong),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkPurple,
        contentTextStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusInfo)),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.purple,
        linearTrackColor: AppColors.white,
      ),
    );
  }
}

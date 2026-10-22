import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The project's type scale.
///
/// These used to be expressed with `flutter_screenutil`'s `.sp` against a
/// 1440x900 design size. `ScreenUtilInit` scales `.sp` by `width / 1440`, so on
/// a ~400dp phone every label collapsed to roughly a quarter of its intended
/// size — the "text and icons are too small, it was built for a laptop"
/// report in concrete form.
///
/// Sizes are now plain logical pixels, so they read the same on a phone, an
/// iPad and a laptop. What changes between breakpoints is the layout
/// (see [ResponsiveUtils]), not the font metrics.
abstract final class AppTextStyles {
  static TextStyle get heading1 => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.2,
      );

  static TextStyle get heading2 => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  static TextStyle get heading3 => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.4,
      );

  static TextStyle get bodyLarge => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle get bodySmall => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.5,
      );

  static TextStyle get label => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
        height: 1.4,
      );

  static TextStyle get button => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        height: 1.2,
      );

  /// Small uppercase label used above a section, e.g. `OVERVIEW`.
  static TextStyle get overline => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 1.2,
        height: 1.2,
      );

  static TextStyle get sidebarItem => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textOnDark,
        height: 1.4,
      );
}

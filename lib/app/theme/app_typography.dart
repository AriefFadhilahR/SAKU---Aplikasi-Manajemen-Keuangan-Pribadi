import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Hierarki tipografi SAKU (Plus Jakarta Sans).
class AppTypography {
  AppTypography._();

  static TextStyle _s(double size, FontWeight w, Color c,
      {double? height, double? spacing}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
      letterSpacing: spacing,
    );
  }

  /// Angka keuangan besar.
  static TextStyle display({Color color = AppColors.navy, double size = 34}) =>
      _s(size, FontWeight.w800, color, height: 1.15, spacing: -0.8);

  static TextStyle title({Color color = AppColors.navy, double size = 22}) =>
      _s(size, FontWeight.w700, color, height: 1.25, spacing: -0.4);

  static TextStyle section({Color color = AppColors.navy}) =>
      _s(16, FontWeight.w700, color, height: 1.3, spacing: -0.2);

  static TextStyle body({Color color = AppColors.navy, FontWeight? weight}) =>
      _s(14, weight ?? FontWeight.w500, color, height: 1.45);

  static TextStyle bodyStrong({Color color = AppColors.navy}) =>
      _s(14, FontWeight.w700, color, height: 1.4);

  static TextStyle caption({Color color = AppColors.muted}) =>
      _s(12, FontWeight.w500, color, height: 1.4);

  static TextStyle label({Color color = AppColors.muted}) =>
      _s(11, FontWeight.w700, color, height: 1.2, spacing: 1.0);
}

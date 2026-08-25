import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

/// Typography and text styles for the Hippo app.
abstract class AppTypography {
  // Headings (Poppins)
  static final TextStyle heading1 = GoogleFonts.poppins(
    fontSize: 28,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.textPrimary,
  );

  static final TextStyle heading2 = GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
  );

  static final TextStyle heading3 = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
  );

  static final TextStyle heading4 = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
  );

  // Body (Inter)
  static final TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textPrimary,
  );

  static final TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
  );

  static final TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
  );

  // Interactive & UI Elements
  static final TextStyle buttonText = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.white,
  );

  static final TextStyle labelText = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textSecondary,
  );

  static final TextStyle timeText = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.primaryPurple,
  );

  static final TextStyle medicineName = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
  );

  static final TextStyle dosageText = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textSecondary,
  );

  static final TextStyle badgeText = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600, // SemiBold
  );

  // Stats
  static final TextStyle statNumber = GoogleFonts.poppins(
    fontSize: 36,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.primaryPurple,
  );

  static final TextStyle statLabel = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
  );
}

/// Alias for AppTypography
typedef AppTextStyles = AppTypography;

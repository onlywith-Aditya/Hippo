import 'package:flutter/material.dart';

/// Color palette and theme colors for the Hippo app.
abstract class AppColors {
  // Primary & Purple Shades
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color darkPurple = Color(0xFF5B21B6);
  static const Color lightPurple = Color(0xFFEDE9FE);
  static const Color mediumPurple = Color(0xFFA78BFA);
  static const Color accentPurple = Color(0xFF8B5CF6);

  // Surface & Background
  static const Color background = Color(0xFFFAFAFA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color borderColor = Color(0xFFE5E7EB);

  // Typography
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);

  // Status & Feedback Colors
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningYellow = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);

  // Gradients
  static const Color gradientStart = Color(0xFF7C3AED);
  static const Color gradientEnd = Color(0xFF5B21B6);

  // Shadows
  static const Color purpleShadow = Color.fromRGBO(124, 58, 237, 0.4);
  static const Color purpleShadowLight = Color.fromRGBO(124, 58, 237, 0.2);

  // Gradient Colors List for Purple Headers
  static const List<Color> purpleHeaderGradient = [
    gradientStart,
    gradientEnd,
  ];

  // Status Badge Colors (taken, pending, missed)
  static const StatusBadgeColors statusTaken = StatusBadgeColors(
    background: Color(0xFFD1FAE5),
    foreground: successGreen,
    border: Color(0xFFA7F3D0),
  );

  static const StatusBadgeColors statusPending = StatusBadgeColors(
    background: Color(0xFFFEF3C7),
    foreground: warningYellow,
    border: Color(0xFFFDE68A),
  );

  static const StatusBadgeColors statusMissed = StatusBadgeColors(
    background: Color(0xFFFEE2E2),
    foreground: errorRed,
    border: Color(0xFFFCA5A5),
  );

  /// Helper map for status badge colors by string key
  static const Map<String, StatusBadgeColors> statusBadgeColors = {
    'taken': statusTaken,
    'pending': statusPending,
    'missed': statusMissed,
  };
}

/// Helper class holding background, foreground (text/icon), and border colors for status badges.
class StatusBadgeColors {
  final Color background;
  final Color foreground;
  final Color border;

  const StatusBadgeColors({
    required this.background,
    required this.foreground,
    required this.border,
  });
}

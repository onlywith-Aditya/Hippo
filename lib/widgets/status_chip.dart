import 'package:flutter/material.dart';

import '../models/dose_model.dart';
import '../models/medicine_model.dart';
import '../theme/colors.dart';

/// Supported status variants for StatusChip.
enum MedicationStatusType {
  taken('TAKEN'),
  pending('PENDING'),
  missed('MISSED'),
  skipped('SKIPPED');

  final String defaultLabel;
  const MedicationStatusType(this.defaultLabel);

  static MedicationStatusType fromString(String? val) {
    if (val == null) return MedicationStatusType.pending;
    final clean = val.trim().toLowerCase();
    if (clean == 'taken' || clean == 'completed' || clean == 'done') {
      return MedicationStatusType.taken;
    }
    if (clean == 'missed' || clean == 'overdue') {
      return MedicationStatusType.missed;
    }
    if (clean == 'skipped' || clean == 'skip') {
      return MedicationStatusType.skipped;
    }
    return MedicationStatusType.pending;
  }
}

/// A reusable, highly customizable status chip widget designed for
/// medication compliance and schedule tracking.
///
/// Features:
/// - **TAKEN**: Green background (`#D1FAE5`), green checkmark icon, emerald green text.
/// - **PENDING**: Amber background (`#FEF3C7`), amber clock icon, amber/yellow text.
/// - **MISSED**: Red background (`#FEE2E2`), red close icon, crimson red text.
/// - **SKIPPED**: Gray background (`#F3F4F6`), gray skip/redo icon, slate gray text.
class StatusChip extends StatelessWidget {
  final MedicationStatusType status;
  final String? label;
  final bool showIcon;
  final bool showBorder;
  final double fontSize;
  final double iconSize;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const StatusChip({
    super.key,
    required this.status,
    this.label,
    this.showIcon = true,
    this.showBorder = true,
    this.fontSize = 11,
    this.iconSize = 13,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius,
    this.onTap,
  });

  /// Factory constructor for TAKEN status.
  const StatusChip.taken({
    super.key,
    this.label,
    this.showIcon = true,
    this.showBorder = true,
    this.fontSize = 11,
    this.iconSize = 13,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius,
    this.onTap,
  }) : status = MedicationStatusType.taken;

  /// Factory constructor for PENDING status.
  const StatusChip.pending({
    super.key,
    this.label,
    this.showIcon = true,
    this.showBorder = true,
    this.fontSize = 11,
    this.iconSize = 13,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius,
    this.onTap,
  }) : status = MedicationStatusType.pending;

  /// Factory constructor for MISSED status.
  const StatusChip.missed({
    super.key,
    this.label,
    this.showIcon = true,
    this.showBorder = true,
    this.fontSize = 11,
    this.iconSize = 13,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius,
    this.onTap,
  }) : status = MedicationStatusType.missed;

  /// Factory constructor for SKIPPED status.
  const StatusChip.skipped({
    super.key,
    this.label,
    this.showIcon = true,
    this.showBorder = true,
    this.fontSize = 11,
    this.iconSize = 13,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius,
    this.onTap,
  }) : status = MedicationStatusType.skipped;

  /// Factory constructor from DoseStatus model enum.
  factory StatusChip.fromDoseStatus(
    DoseStatus doseStatus, {
    Key? key,
    String? label,
    bool showIcon = true,
    bool showBorder = true,
    double fontSize = 11,
    double iconSize = 13,
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    BorderRadius? borderRadius,
    VoidCallback? onTap,
  }) {
    MedicationStatusType type;
    switch (doseStatus) {
      case DoseStatus.taken:
        type = MedicationStatusType.taken;
        break;
      case DoseStatus.missed:
        type = MedicationStatusType.missed;
        break;
      case DoseStatus.snoozed:
      case DoseStatus.pending:
        type = MedicationStatusType.pending;
        break;
    }
    return StatusChip(
      key: key,
      status: type,
      label: label ?? (doseStatus == DoseStatus.snoozed ? 'SNOOZED' : null),
      showIcon: showIcon,
      showBorder: showBorder,
      fontSize: fontSize,
      iconSize: iconSize,
      padding: padding,
      borderRadius: borderRadius,
      onTap: onTap,
    );
  }

  /// Factory constructor from AdherenceStatus model enum.
  factory StatusChip.fromAdherenceStatus(
    AdherenceStatus adherenceStatus, {
    Key? key,
    String? label,
    bool showIcon = true,
    bool showBorder = true,
    double fontSize = 11,
    double iconSize = 13,
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    BorderRadius? borderRadius,
    VoidCallback? onTap,
  }) {
    MedicationStatusType type;
    switch (adherenceStatus) {
      case AdherenceStatus.taken:
        type = MedicationStatusType.taken;
        break;
      case AdherenceStatus.missed:
        type = MedicationStatusType.missed;
        break;
      case AdherenceStatus.skipped:
        type = MedicationStatusType.skipped;
        break;
      case AdherenceStatus.snoozed:
        type = MedicationStatusType.pending;
        break;
    }
    return StatusChip(
      key: key,
      status: type,
      label: label ??
          (adherenceStatus == AdherenceStatus.snoozed ? 'SNOOZED' : null),
      showIcon: showIcon,
      showBorder: showBorder,
      fontSize: fontSize,
      iconSize: iconSize,
      padding: padding,
      borderRadius: borderRadius,
      onTap: onTap,
    );
  }

  /// Factory constructor from raw String status (e.g. "taken", "pending").
  factory StatusChip.fromString(
    String statusString, {
    Key? key,
    String? label,
    bool showIcon = true,
    bool showBorder = true,
    double fontSize = 11,
    double iconSize = 13,
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    BorderRadius? borderRadius,
    VoidCallback? onTap,
  }) {
    return StatusChip(
      key: key,
      status: MedicationStatusType.fromString(statusString),
      label: label,
      showIcon: showIcon,
      showBorder: showBorder,
      fontSize: fontSize,
      iconSize: iconSize,
      padding: padding,
      borderRadius: borderRadius,
      onTap: onTap,
    );
  }

  // --- Visual Styling Resolvers ---

  Color get _backgroundColor {
    switch (status) {
      case MedicationStatusType.taken:
        return const Color(0xFFD1FAE5); // Green-100
      case MedicationStatusType.pending:
        return const Color(0xFFFEF3C7); // Amber-100
      case MedicationStatusType.missed:
        return const Color(0xFFFEE2E2); // Red-100
      case MedicationStatusType.skipped:
        return const Color(0xFFF3F4F6); // Gray-100
    }
  }

  Color get _foregroundColor {
    switch (status) {
      case MedicationStatusType.taken:
        return AppColors.successGreen; // Emerald green
      case MedicationStatusType.pending:
        return const Color(0xFFD97706); // Amber-600
      case MedicationStatusType.missed:
        return AppColors.errorRed; // Red-600
      case MedicationStatusType.skipped:
        return const Color(0xFF4B5563); // Gray-600
    }
  }

  Color get _borderColor {
    switch (status) {
      case MedicationStatusType.taken:
        return const Color(0xFFA7F3D0); // Green-200
      case MedicationStatusType.pending:
        return const Color(0xFFFDE68A); // Amber-200
      case MedicationStatusType.missed:
        return const Color(0xFFFCA5A5); // Red-200
      case MedicationStatusType.skipped:
        return const Color(0xFFE5E7EB); // Gray-200
    }
  }

  IconData get _iconData {
    switch (status) {
      case MedicationStatusType.taken:
        return Icons.check_circle_rounded;
      case MedicationStatusType.pending:
        return Icons.access_time_filled_rounded;
      case MedicationStatusType.missed:
        return Icons.cancel_rounded;
      case MedicationStatusType.skipped:
        return Icons.skip_next_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayText = label ?? status.defaultLabel;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(10);

    Widget chipContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: effectiveRadius,
        border: showBorder ? Border.all(color: _borderColor, width: 1) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showIcon) ...[
            Icon(
              _iconData,
              size: iconSize,
              color: _foregroundColor,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            displayText,
            style: TextStyle(
              color: _foregroundColor,
              fontWeight: FontWeight.w800,
              fontSize: fontSize,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: chipContent,
      );
    }

    return chipContent;
  }
}

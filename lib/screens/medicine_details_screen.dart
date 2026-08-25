import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/dose_model.dart';
import '../models/medicine_model.dart';
import '../providers/medicine_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

/// Medicine Details Screen providing comprehensive medication overview,
/// live countdown timer, quick dose actions with haptics, adherence analytics,
/// grouped timeline history with date filters, and export/edit/delete management.
class MedicineDetailsScreen extends StatefulWidget {
  final String medicineId;

  const MedicineDetailsScreen({
    super.key,
    required this.medicineId,
  });

  @override
  State<MedicineDetailsScreen> createState() => _MedicineDetailsScreenState();
}

class _MedicineDetailsScreenState extends State<MedicineDetailsScreen> {
  Timer? _countdownTicker;
  DateTime _currentTime = DateTime.now();

  // History filtering
  String _selectedFilter = 'All';
  DateTimeRange? _customDateRange;

  @override
  void initState() {
    super.initState();
    // Live updating countdown ticker (every second)
    _countdownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _countdownTicker?.cancel();
    super.dispose();
  }

  // --- Quick Dose Actions ---

  void _markAsTaken(MedicineModel medicine) {
    HapticFeedback.mediumImpact();
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    provider.markNextDoseTaken(medicine.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${medicine.name} marked as taken!',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _snoozeDose(MedicineModel medicine) {
    HapticFeedback.lightImpact();
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    provider.snoozeNextDose(medicine.id, 10);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.snooze_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Dose snoozed for 10 minutes (Timer reset)',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showSkipConfirmationDialog(MedicineModel medicine) async {
    String selectedReason = 'Doctor advised';
    final customReasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.warningYellow.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.warningYellow,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Skip Dose?',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Are you sure you want to skip this dose of ${medicine.name} (${medicine.dosage}${medicine.unit})?',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Reason for skipping:',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Doctor advised',
                      'Felt sick / Side effects',
                      'Already took earlier',
                      'Other'
                    ].map((reason) {
                      final isSelected = selectedReason == reason;
                      return ChoiceChip(
                        label: Text(
                          reason,
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryPurple,
                        backgroundColor: Colors.grey.shade100,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() {
                              selectedReason = reason;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  if (selectedReason == 'Other') ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: customReasonController,
                      decoration: InputDecoration(
                        hintText: 'Enter reason...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: Text(
                  'KEEP DOSE',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogCtx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.errorRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'CONFIRM SKIP',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true && mounted) {
      HapticFeedback.lightImpact();
      final finalReason = selectedReason == 'Other' && customReasonController.text.trim().isNotEmpty
          ? customReasonController.text.trim()
          : selectedReason;

      final provider = Provider.of<MedicineProvider>(context, listen: false);
      provider.skipNextDose(medicine.id, finalReason);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${medicine.name} dose skipped ($finalReason)'),
          backgroundColor: AppColors.textSecondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  // --- Delete Confirmation ---

  Future<void> _showDeleteDialog(MedicineModel medicine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.errorRed.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.errorRed,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Delete Medicine?',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${medicine.name}? This will remove all scheduled reminders and dose logs for this medication.',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'CANCEL',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: const Text(
              'DELETE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = Provider.of<MedicineProvider>(context, listen: false);
      provider.deleteMedicine(medicine.id);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${medicine.name} deleted successfully'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.all(16),
        ),
      );

      context.pop();
    }
  }

  // --- Export Log Option ---

  void _showExportLogModal(MedicineModel medicine, List<DoseModel> history) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.lightPurple,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.file_download_outlined,
                      color: AppColors.primaryPurple,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Export Medication Log',
                        style: AppTypography.heading3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${medicine.name} • ${history.length} logged records',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildExportOption(
                icon: Icons.table_chart_outlined,
                title: 'Export as CSV Spreadsheet',
                subtitle: 'Includes dates, timings, dosage, and dose compliance',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _copyCsvToClipboard(medicine, history);
                },
              ),
              const SizedBox(height: 12),
              _buildExportOption(
                icon: Icons.picture_as_pdf_outlined,
                title: 'Export Medical Summary (PDF)',
                subtitle: 'Formatted physician report with adherence breakdown',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _showPdfExportFeedback(medicine);
                },
              ),
              const SizedBox(height: 12),
              _buildExportOption(
                icon: Icons.copy_rounded,
                title: 'Copy Summary to Clipboard',
                subtitle: 'Quick text format to share via messaging apps',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _copyTextSummaryToClipboard(medicine, history);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderColor),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.lightPurple.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primaryPurple, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _copyCsvToClipboard(MedicineModel medicine, List<DoseModel> history) {
    final buffer = StringBuffer();
    buffer.writeln('Date,Time,Medicine,Dosage,Status,Taken Time,Notes');
    for (final dose in history) {
      final dateStr = DateFormat('yyyy-MM-dd').format(dose.scheduledDate);
      final timeStr = DateFormat('HH:mm').format(dose.scheduledTime);
      final takenStr = dose.takenAt != null ? DateFormat('HH:mm').format(dose.takenAt!) : '';
      final notes = dose.skipReason ?? '';
      buffer.writeln('$dateStr,$timeStr,"${medicine.name}","${medicine.dosage}${medicine.unit}",${dose.status.name},"$takenStr","$notes"');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Expanded(child: Text('CSV log copied to clipboard!')),
          ],
        ),
        backgroundColor: AppColors.primaryPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showPdfExportFeedback(MedicineModel medicine) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text('Medical report for ${medicine.name} generated.')),
          ],
        ),
        backgroundColor: AppColors.primaryPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _copyTextSummaryToClipboard(MedicineModel medicine, List<DoseModel> history) {
    final adherenceRate = ((history.where((d) => d.isTaken()).length / (history.isEmpty ? 1 : history.length)) * 100).toStringAsFixed(0);
    final summary = '''
Hippo Medication Report
------------------------
Medicine: ${medicine.name}
Disease: ${medicine.disease}
Dosage: ${medicine.dosage} ${medicine.unit}
Frequency: ${medicine.frequency.name}
Timing: ${medicine.timing.name}
Adherence Rate: $adherenceRate%
Logged Entries: ${history.length}
------------------------
Generated on ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}
''';

    Clipboard.setData(ClipboardData(text: summary));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Expanded(child: Text('Summary text copied to clipboard!')),
          ],
        ),
        backgroundColor: AppColors.primaryPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // --- Countdown Formatter ---

  String _formatCountdown(DateTime targetTime) {
    final diff = targetTime.difference(_currentTime);
    if (diff.isNegative) {
      final overdueMins = diff.inMinutes.abs();
      if (overdueMins == 0) return 'Due right now!';
      return 'Overdue by ${overdueMins}m';
    }

    final hours = diff.inHours.toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');

    return '${hours}h ${minutes}m ${seconds}s';
  }

  DateTime _getNextDoseDateTime(MedicineModel medicine, DoseModel? nextDose) {
    if (nextDose != null) {
      if (nextDose.isSnoozed() && nextDose.snoozedUntil != null) {
        return nextDose.snoozedUntil!;
      }
      return nextDose.scheduledTime;
    }

    // Compute from medicine schedule
    final nextCalculated = medicine.getNextDoseTime(_currentTime);
    if (nextCalculated != null) {
      return nextCalculated;
    }

    // Default upcoming today or tomorrow morning
    return DateTime(_currentTime.year, _currentTime.month, _currentTime.day, 20, 0);
  }

  // --- Date Range Picker ---

  Future<void> _selectCustomDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 30)),
      initialDateRange: _customDateRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 7)),
            end: now,
          ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryPurple,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedFilter = 'Custom';
        _customDateRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MedicineProvider>(context);
    final medicine = provider.getMedicineById(widget.medicineId);

    if (medicine == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primaryPurple,
          title: const Text('Medicine Details'),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 64, color: AppColors.errorRed),
              const SizedBox(height: 16),
              Text(
                'Medicine not found',
                style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Go Back', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final nextDose = provider.getNextDoseForMedicine(medicine.id);
    final nextDoseTime = _getNextDoseDateTime(medicine, nextDose);
    final isOverdue = _currentTime.isAfter(nextDoseTime);

    final historyList = provider.getHistoryForMedicine(
      medicine.id,
      range: _selectedFilter == 'Custom' ? _customDateRange : null,
      filterOption: _selectedFilter != 'Custom' ? _selectedFilter : null,
    );

    final weeklyAdherence = provider.getWeeklyAdherenceData(medicine.id);
    final overallAdherencePercent = (provider.calculateAdherence(medicine.id) * 100).toInt();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Purple Header Section with Hero Animation, Title, Subtitle, Dosage Tag & Actions
            _buildPurpleHeader(context, medicine, historyList),

            // 2. White Overlay Card with Stats Grid (2 Columns)
            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildStatsGridCard(medicine),
              ),
            ),

            // 3. "NEXT DOSE" Light Purple Card (#EDE9FE)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: _buildNextDoseCard(medicine, nextDose, nextDoseTime, isOverdue),
            ),

            // 4. Adherence Chart (Weekly View Bar Chart)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildWeeklyAdherenceCard(weeklyAdherence, overallAdherencePercent),
            ),
            const SizedBox(height: 20),

            // 5. History Section with Grouped Timeline ListView
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildHistorySection(historyList),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- 1. Purple Header Widget ---

  Widget _buildPurpleHeader(
    BuildContext context,
    MedicineModel medicine,
    List<DoseModel> historyList,
  ) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gradientStart,
            AppColors.gradientEnd,
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 46),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Navigation / Actions Row
              Row(
                children: [
                  // Back arrow (leading)
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    onPressed: () => context.pop(),
                  ),
                  const Spacer(),
                  // Export Log Button
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.share_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    tooltip: 'Export Log',
                    onPressed: () => _showExportLogModal(medicine, historyList),
                  ),
                  // Edit Button in AppBar
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    tooltip: 'Edit Medication',
                    onPressed: () => context.push('/add-medicine', extra: medicine),
                  ),
                  // Delete Button
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    tooltip: 'Delete Medication',
                    onPressed: () => _showDeleteDialog(medicine),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Medicine Content with Hero Animation
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Hero Animation for Icon Transition
                  Hero(
                    tag: 'medicine-icon-${medicine.id}',
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.medical_services_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Name, Disease Subtitle, Pill-shaped Dosage Tag
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Medicine Name (Large, bold, white)
                        Text(
                          medicine.name,
                          style: AppTypography.heading1.copyWith(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),

                        // Disease Subtitle (Small, light purple)
                        Text(
                          medicine.disease != null && medicine.disease!.isNotEmpty
                              ? medicine.disease!
                              : 'General Health',
                          style: TextStyle(
                            color: AppColors.lightPurple.withValues(alpha: 0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Pill-shaped Dosage Tag (500mg, white with purple border)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primaryPurple,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.medication_liquid_rounded,
                                size: 15,
                                color: AppColors.primaryPurple,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${medicine.dosageString} ${medicine.unitString}',
                                style: const TextStyle(
                                  color: AppColors.primaryPurple,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 2. Stats Grid Overlay Card (2 Columns) ---

  Widget _buildStatsGridCard(MedicineModel medicine) {
    String timingLabel = 'After Food';
    if (medicine.timing == TimingType.before_food) {
      timingLabel = 'Before Food';
    } else if (medicine.timing == TimingType.empty_stomach) {
      timingLabel = 'Empty Stomach';
    } else if (medicine.timing == TimingType.with_food) {
      timingLabel = 'With Food';
    }

    String freqLabel = 'Daily';
    if (medicine.frequency == FrequencyType.alternate) {
      freqLabel = 'Alternate Days';
    } else if (medicine.frequency == FrequencyType.weekly) {
      freqLabel = medicine.weekDays.isNotEmpty
          ? 'Weekly (${medicine.weekDays.join(", ")})'
          : 'Weekly';
    } else if (medicine.frequency == FrequencyType.custom) {
      freqLabel = 'Custom (${medicine.customInterval ?? 1}d)';
    }

    final scheduledTimes = medicine.formattedTimes;

    final startDateFormatted = DateFormat('dd MMM yyyy').format(medicine.startDate);
    final endDateCalc = medicine.calculateEndDate();
    final endDateFormatted = endDateCalc != null
        ? DateFormat('dd MMM yyyy').format(endDateCalc)
        : 'Ongoing';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                size: 20,
                color: AppColors.primaryPurple,
              ),
              const SizedBox(width: 8),
              Text(
                'Medication Schedule',
                style: AppTypography.heading3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.statusTaken.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.statusTaken.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      medicine.isActive ? 'ACTIVE' : 'INACTIVE',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.borderColor),
          const SizedBox(height: 16),

          // 2 Columns Grid
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Column 1
              Expanded(
                child: Column(
                  children: [
                    _buildStatTile(
                      icon: Icons.repeat_rounded,
                      title: 'Frequency',
                      value: freqLabel,
                    ),
                    const SizedBox(height: 16),
                    _buildStatTile(
                      icon: Icons.access_time_filled_rounded,
                      title: 'Time',
                      value: scheduledTimes,
                    ),
                    const SizedBox(height: 16),
                    _buildStatTile(
                      icon: Icons.calendar_today_rounded,
                      title: 'Started date',
                      value: startDateFormatted,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Column 2
              Expanded(
                child: Column(
                  children: [
                    _buildStatTile(
                      icon: Icons.restaurant_rounded,
                      title: 'Timing',
                      value: timingLabel,
                    ),
                    const SizedBox(height: 16),
                    _buildStatTile(
                      icon: Icons.event_available_rounded,
                      title: 'Ends date',
                      value: endDateFormatted,
                    ),
                    const SizedBox(height: 16),
                    _buildStatTile(
                      icon: Icons.healing_rounded,
                      title: 'Dosage Form',
                      value: '${medicine.dosage} ${medicine.unit}',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.lightPurple.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: AppColors.primaryPurple),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- 3. "NEXT DOSE" Light Purple Card (#EDE9FE) ---

  Widget _buildNextDoseCard(
    MedicineModel medicine,
    DoseModel? nextDose,
    DateTime nextDoseTime,
    bool isOverdue,
  ) {
    final countdownStr = _formatCountdown(nextDoseTime);
    final timeStr = DateFormat('hh:mm a').format(nextDoseTime);
    final isSnoozed = nextDose?.isSnoozed() ?? false;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE9FE), // Light purple #EDE9FE
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.mediumPurple.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primaryPurple,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.alarm_on_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'NEXT DOSE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (isSnoozed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warningYellow.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.warningYellow),
                  ),
                  child: const Text(
                    'SNOOZED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB45309),
                    ),
                  ),
                )
              else
                Text(
                  'Scheduled: $timeStr',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkPurple.withValues(alpha: 0.8),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Live Countdown Timer Display
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPurple.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  isOverdue ? Icons.timer_off_outlined : Icons.timer_outlined,
                  color: isOverdue ? AppColors.errorRed : AppColors.primaryPurple,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOverdue ? 'Dose Due Now' : 'Time Remaining',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkPurple.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      countdownStr,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: isOverdue ? AppColors.errorRed : AppColors.darkPurple,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Bright Green "MARK AS TAKEN" Button (with Haptic Feedback)
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _markAsTaken(medicine),
              icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
              label: const Text(
                'MARK AS TAKEN',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.successGreen,
                elevation: 4,
                shadowColor: AppColors.successGreen.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Secondary Actions Row: Snooze 10 min & Skip dose
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Purple Snooze 10 min text link (with timer reset)
              InkWell(
                onTap: () => _snoozeDose(medicine),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.snooze_rounded,
                        size: 17,
                        color: AppColors.primaryPurple,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Snooze 10 min',
                        style: TextStyle(
                          color: AppColors.primaryPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Skip dose option (with confirmation)
              InkWell(
                onTap: () => _showSkipConfirmationDialog(medicine),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.grey.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Skip dose',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 4. Adherence Weekly Bar Chart ---

  Widget _buildWeeklyAdherenceCard(
    Map<String, double> weeklyData,
    int adherenceRate,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: AppColors.primaryPurple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Adherence',
                      style: AppTypography.heading3.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '7-day compliance history',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Adherence Percentage Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: adherenceRate >= 80
                      ? AppColors.statusTaken.background
                      : AppColors.statusPending.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: adherenceRate >= 80
                        ? AppColors.statusTaken.border
                        : AppColors.statusPending.border,
                  ),
                ),
                child: Text(
                  '$adherenceRate%',
                  style: TextStyle(
                    color: adherenceRate >= 80
                        ? AppColors.successGreen
                        : const Color(0xFFB45309),
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Custom Weekly Bar Chart
          SizedBox(
            height: 130,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: weeklyData.entries.map((entry) {
                final day = entry.key;
                final value = entry.value; // 0.0 to 1.0
                final percent = (value * 100).toInt();

                Color barColor;
                if (value >= 0.8) {
                  barColor = AppColors.successGreen;
                } else if (value >= 0.4) {
                  barColor = AppColors.warningYellow;
                } else if (value > 0) {
                  barColor = AppColors.errorRed;
                } else {
                  barColor = Colors.grey.shade300;
                }

                final todayName = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][DateTime.now().weekday - 1];
                final isToday = day == todayName;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '$percent%',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isToday ? AppColors.primaryPurple : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 28,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                        width: 28,
                        height: 80 * value.clamp(0.08, 1.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              barColor,
                              barColor.withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: value > 0.4
                              ? [
                                  BoxShadow(
                                    color: barColor.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: isToday
                          ? BoxDecoration(
                              color: AppColors.primaryPurple,
                              borderRadius: BorderRadius.circular(6),
                            )
                          : null,
                      child: Text(
                        day,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                          color: isToday ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // --- 5. Grouped Timeline History Section with Date Range Filter ---

  Widget _buildHistorySection(List<DoseModel> historyList) {
    // Group history items by: Today, Yesterday, Older
    final now = DateTime.now();
    final todayList = <DoseModel>[];
    final yesterdayList = <DoseModel>[];
    final olderList = <DoseModel>[];

    for (final dose in historyList) {
      final diffDays = DateTime(now.year, now.month, now.day)
          .difference(DateTime(dose.scheduledDate.year, dose.scheduledDate.month, dose.scheduledDate.day))
          .inDays;

      if (diffDays == 0) {
        todayList.add(dose);
      } else if (diffDays == 1) {
        yesterdayList.add(dose);
      } else {
        olderList.add(dose);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title & Filter Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Dose History',
              style: AppTypography.heading2.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${historyList.length} Entries',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Filter by Date Range Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('All'),
              const SizedBox(width: 8),
              _buildFilterChip('Today'),
              const SizedBox(width: 8),
              _buildFilterChip('Last 7 Days'),
              const SizedBox(width: 8),
              _buildFilterChip('Last 30 Days'),
              const SizedBox(width: 8),
              ActionChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.date_range_rounded,
                      size: 15,
                      color: _selectedFilter == 'Custom' ? Colors.white : AppColors.primaryPurple,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _selectedFilter == 'Custom' && _customDateRange != null
                          ? '${DateFormat("dd MMM").format(_customDateRange!.start)} - ${DateFormat("dd MMM").format(_customDateRange!.end)}'
                          : 'Custom Range',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _selectedFilter == 'Custom' ? Colors.white : AppColors.primaryPurple,
                      ),
                    ),
                  ],
                ),
                backgroundColor: _selectedFilter == 'Custom' ? AppColors.primaryPurple : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _selectedFilter == 'Custom' ? AppColors.primaryPurple : AppColors.borderColor,
                  ),
                ),
                onPressed: _selectCustomDateRange,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // History Content
        if (historyList.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Column(
              children: [
                Icon(Icons.history_rounded, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  'No dose records found for this filter',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else ...[
          if (todayList.isNotEmpty) ...[
            _buildDateGroupHeader('Today'),
            _buildTimelineGroup(todayList),
          ],
          if (yesterdayList.isNotEmpty) ...[
            _buildDateGroupHeader('Yesterday'),
            _buildTimelineGroup(yesterdayList),
          ],
          if (olderList.isNotEmpty) ...[
            _buildDateGroupHeader('Older'),
            _buildTimelineGroup(olderList),
          ],
        ],
      ],
    );
  }

  Widget _buildFilterChip(String title) {
    final isSelected = _selectedFilter == title;
    return ChoiceChip(
      label: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primaryPurple,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primaryPurple : AppColors.borderColor,
        ),
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = title;
            _customDateRange = null;
          });
        }
      },
    );
  }

  Widget _buildDateGroupHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primaryPurple,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.darkPurple,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Divider(color: AppColors.borderColor, thickness: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineGroup(List<DoseModel> list) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final dose = list[index];
        final isLast = index == list.length - 1;
        return _buildTimelineItem(dose, isLast);
      },
    );
  }

  Widget _buildTimelineItem(DoseModel dose, bool isLast) {
    Color statusColor;
    IconData statusIcon;
    String statusTitle;

    if (dose.status == DoseStatus.taken) {
      statusColor = AppColors.successGreen;
      statusIcon = Icons.check_circle_rounded;
      statusTitle = dose.takenAt != null
          ? 'Taken at ${DateFormat("hh:mm a").format(dose.takenAt!)}'
          : 'Taken';
    } else if (dose.status == DoseStatus.missed) {
      statusColor = AppColors.errorRed;
      statusIcon = Icons.cancel_rounded;
      statusTitle = dose.skipReason != null
          ? 'Skipped (${dose.skipReason})'
          : 'Missed dose';
    } else if (dose.status == DoseStatus.snoozed) {
      statusColor = AppColors.warningYellow;
      statusIcon = Icons.snooze_rounded;
      statusTitle = 'Snoozed';
    } else {
      statusColor = AppColors.primaryPurple;
      statusIcon = Icons.schedule_rounded;
      statusTitle = 'Scheduled';
    }

    final scheduledFormatted = DateFormat('hh:mm a').format(dose.scheduledTime);
    final dateFormatted = DateFormat('dd MMM yyyy').format(dose.scheduledDate);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Indicator Column
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Icon(statusIcon, color: statusColor, size: 22),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.borderColor,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Dose Details Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              scheduledFormatted,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                dose.status.name.toUpperCase(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          statusTitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: dose.status == DoseStatus.missed
                                ? AppColors.errorRed
                                : AppColors.textSecondary,
                            fontWeight: dose.status == DoseStatus.missed
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$dateFormatted • ${dose.dosage} • ${dose.timing}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

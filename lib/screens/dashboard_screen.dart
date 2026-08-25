import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dose_model.dart';
import '../models/medicine_model.dart';
import '../providers/medicine_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

/// Dashboard screen with purple gradient header, today's schedule,
/// adherence progress, slidable list, and bottom navigation.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentNavIndex = 0;
  String _userInitials = 'JD';
  String _userName = 'Alex';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? 'Alex Developer';
    setState(() {
      _userName = name.split(' ').first;
      final parts = name.trim().split(' ');
      if (parts.length >= 2) {
        _userInitials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
        _userInitials = parts[0][0].toUpperCase();
      } else {
        _userInitials = 'AD';
      }
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning,';
    } else if (hour < 17) {
      return 'Good afternoon,';
    } else {
      return 'Good evening,';
    }
  }

  void _showQuickAddBottomSheet(BuildContext context) {
    final nameController = TextEditingController();
    final dosageController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quick Add Medication',
                    style: AppTypography.heading2.copyWith(
                      color: AppColors.primaryPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Medicine Name',
                  hintText: 'e.g. Paracetamol',
                  prefixIcon: const Icon(Icons.medication_liquid_rounded, size: 22),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: dosageController,
                decoration: InputDecoration(
                  labelText: 'Dosage (mg)',
                  hintText: 'e.g. 500',
                  prefixIcon: const Icon(Icons.speed, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameController.text.trim().isNotEmpty) {
                      final now = DateTime.now();
                      final parsedDosage =
                          double.tryParse(dosageController.text.trim()) ?? 500.0;
                      final newMed = MedicineModel(
                        id: now.millisecondsSinceEpoch.toString(),
                        name: nameController.text.trim(),
                        disease: 'General Health',
                        dosage: parsedDosage,
                        unit: DosageUnit.mg,
                        frequency: FrequencyType.daily,
                        timing: TimingType.after_food,
                        times: const [TimeOfDay(hour: 8, minute: 0)],
                        startDate: now,
                        createdAt: now,
                        updatedAt: now,
                        isActive: true,
                      );
                      Provider.of<MedicineProvider>(context, listen: false)
                          .addMedicine(newMed);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${newMed.name} added successfully!'),
                          backgroundColor: AppColors.primaryPurple,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'ADD MEDICATION',
                    style: AppTypography.buttonText.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        DateFormat('EEEE, MMM d, yyyy').format(DateTime.now());
    final provider = Provider.of<MedicineProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF6D28D9),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Purple Gradient Header (#7C3AED to #6D28D9)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.white.withValues(alpha: 0.85),
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _userName,
                            style: AppTypography.heading1.copyWith(
                              color: AppColors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      // User Avatar Circle with Initials from SharedPreferences
                      GestureDetector(
                        onTap: () => context.push('/profile'),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.25),
                            border: Border.all(
                              color: AppColors.white,
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _userInitials,
                            style: AppTypography.buttonText.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: AppColors.white.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formattedDate,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. White Overlay Card (rounded top corners)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                  child: RefreshIndicator(
                    onRefresh: () => provider.refreshData(),
                    color: AppColors.primaryPurple,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // "Today's schedule" header with animated counter
                          _buildScheduleHeader(provider),
                          const SizedBox(height: 16),

                          // Grouped medication cards by time blocks
                          _buildGroupedSchedule(provider),
                          const SizedBox(height: 32),

                          // "Your medicines" list section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Your medicines',
                                style: AppTypography.heading2.copyWith(
                                  color: AppColors.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${provider.medicines.length} active',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Slidable List or Empty State
                          _buildMedicinesList(context, provider),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Purple circular FAB (+) triggers bottom sheet for quick add
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickAddBottomSheet(context),
        backgroundColor: AppColors.primaryPurple,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: AppColors.white, size: 28),
      ),

      // BottomNavigationBar with 4 items
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
          if (index == 1) {
            _showQuickAddBottomSheet(context);
          } else if (index == 2) {
            context.push('/schedule');
          } else if (index == 3) {
            context.push('/profile');
          }
        },
        selectedItemColor: AppColors.primaryPurple,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline_rounded),
            label: 'Add',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  /// Builds "Today's schedule" header with animated counter
  Widget _buildScheduleHeader(MedicineProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Today's schedule",
          style: AppTypography.heading2.copyWith(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: 0,
            end: provider.takenDosesCount.toDouble(),
          ),
          duration: const Duration(milliseconds: 600),
          builder: (context, value, child) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.lightPurple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${value.toInt()} of ${provider.totalDosesCount} taken',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.primaryPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Groups doses by MORNING (6-11am), AFTERNOON (12-4pm), EVENING (5-9pm), NIGHT (10pm+)
  Widget _buildGroupedSchedule(MedicineProvider provider) {
    final doses = provider.todayDoses;
    if (doses.isEmpty) {
      return _buildEmptyState(
        'No doses scheduled today',
        'Add a medicine to generate today\'s schedule.',
      );
    }

    final morningDoses = doses.where((d) {
      final h = d.scheduledTime.hour;
      return h >= 6 && h <= 11;
    }).toList();

    final afternoonDoses = doses.where((d) {
      final h = d.scheduledTime.hour;
      return h >= 12 && h <= 16;
    }).toList();

    final eveningDoses = doses.where((d) {
      final h = d.scheduledTime.hour;
      return h >= 17 && h <= 21;
    }).toList();

    final nightDoses = doses.where((d) {
      final h = d.scheduledTime.hour;
      return h >= 22 || h < 6;
    }).toList();

    return Column(
      children: [
        if (morningDoses.isNotEmpty)
          _buildTimeBlockSection('MORNING (6-11am)', morningDoses, provider),
        if (afternoonDoses.isNotEmpty)
          _buildTimeBlockSection('AFTERNOON (12-4pm)', afternoonDoses, provider),
        if (eveningDoses.isNotEmpty)
          _buildTimeBlockSection('EVENING (5-9pm)', eveningDoses, provider),
        if (nightDoses.isNotEmpty)
          _buildTimeBlockSection('NIGHT (10pm+)', nightDoses, provider),
      ],
    );
  }

  Widget _buildTimeBlockSection(
    String title,
    List<DoseModel> doses,
    MedicineProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 8),
          child: Text(
            title,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
              fontSize: 12,
            ),
          ),
        ),
        ...doses.map((dose) => _buildDoseCard(dose, provider)),
      ],
    );
  }

  /// Medication card with pill icon, name, dosage, time, status chip
  Widget _buildDoseCard(DoseModel dose, MedicineProvider provider) {
    final timeStr = DateFormat('hh:mm a').format(dose.scheduledTime);

    Color chipBg;
    Color chipFg;
    IconData chipIcon;
    String statusText;

    if (dose.status == DoseStatus.taken) {
      chipBg = const Color(0xFFD1FAE5);
      chipFg = const Color(0xFF10B981);
      chipIcon = Icons.check_circle_rounded;
      statusText = 'TAKEN';
    } else if (dose.status == DoseStatus.missed) {
      chipBg = const Color(0xFFFEE2E2);
      chipFg = const Color(0xFFEF4444);
      chipIcon = Icons.cancel_rounded;
      statusText = 'MISSED';
    } else {
      chipBg = const Color(0xFFFEF3C7);
      chipFg = const Color(0xFFF59E0B);
      chipIcon = Icons.access_time_rounded;
      statusText = 'PENDING';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryPurple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.medication_rounded,
            color: AppColors.primaryPurple,
            size: 24,
          ),
        ),
        title: Text(
          dose.medicineName,
          style: AppTypography.medicineName.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${dose.dosage} • $timeStr',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        trailing: GestureDetector(
          onTap: () => provider.toggleDoseStatus(dose.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(chipIcon, size: 14, color: chipFg),
                const SizedBox(width: 4),
                Text(
                  statusText,
                  style: TextStyle(
                    color: chipFg,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds "Your medicines" list with flutter_slidable swipe-to-delete
  Widget _buildMedicinesList(BuildContext context, MedicineProvider provider) {
    if (provider.medicines.isEmpty) {
      return _buildEmptyState(
        'No medicines added yet',
        'Tap the + button below to add your first medicine.',
      );
    }

    return Column(
      children: provider.medicines.map((med) {
        final adherence = provider.calculateAdherence(med.id);
        final percentInt = (adherence * 100).toInt();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderColor, width: 1),
          ),
          child: Slidable(
            key: ValueKey(med.id),
            endActionPane: ActionPane(
              motion: const ScrollMotion(),
              dismissible: DismissiblePane(onDismissed: () {
                provider.deleteMedicine(med.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${med.name} deleted'),
                    backgroundColor: AppColors.errorRed,
                  ),
                );
              }),
              children: [
                SlidableAction(
                  onPressed: (_) {
                    provider.deleteMedicine(med.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${med.name} deleted'),
                        backgroundColor: AppColors.errorRed,
                      ),
                    );
                  },
                  backgroundColor: AppColors.errorRed,
                  foregroundColor: Colors.white,
                  icon: Icons.delete_outline,
                  label: 'Delete',
                ),
              ],
            ),
            child: ListTile(
              onTap: () => context.push('/medicine/${med.id}'),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: Hero(
                tag: 'medicine-icon-${med.id}',
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurple.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.medical_services_rounded,
                    color: AppColors.primaryPurple,
                    size: 22,
                  ),
                ),
              ),
              title: Text(
                med.getDisplayName(),
                style: AppTypography.medicineName.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    '${med.disease} • ${med.timing.name}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Adherence Progress Bar (0-100%)
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: adherence,
                            minHeight: 6,
                            backgroundColor: AppColors.borderColor,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primaryPurple,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$percentInt%',
                        style: AppTypography.badgeText.copyWith(
                          color: AppColors.primaryPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Empty state illustration when no medicines
  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.note_alt_rounded,
              color: AppColors.primaryPurple,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTypography.heading3.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}


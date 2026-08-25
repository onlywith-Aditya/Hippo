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
import '../widgets/status_chip.dart';

/// Comprehensive Schedule Screen featuring daily timeline with swipe actions,
/// full month calendar view with adherence heatmaps, all medications grid/list,
/// interactive date navigation, search/filter, and quick reminder FAB.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  // Navigation
  final int _currentNavIndex = 2; // Schedule index

  // Tabs & Views
  late TabController _tabController;
  bool _isCalendarView = false;
  bool _isGridView = false;

  // Selected Dates
  DateTime _selectedDate = DateTime.now();
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _weekStartDate = DateTime.now().subtract(
    Duration(days: DateTime.now().weekday - 1),
  );

  // Search, Sort & Filter
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All'; // All, Morning, Afternoon, Evening, Night
  String _selectedSort = 'Name'; // Name, Time, Adherence

  // Notification Banner
  bool _showUpcomingBanner = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // --- Date Helpers ---

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _previousWeek() {
    setState(() {
      _weekStartDate = _weekStartDate.subtract(const Duration(days: 7));
      _selectedDate = _weekStartDate;
    });
  }

  void _nextWeek() {
    setState(() {
      _weekStartDate = _weekStartDate.add(const Duration(days: 7));
      _selectedDate = _weekStartDate;
    });
  }

  void _previousMonth() {
    setState(() {
      _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1);
    });
  }

  // --- Dose Actions with Haptics ---

  void _markDoseTaken(DoseModel dose) {
    HapticFeedback.mediumImpact();
    final provider = Provider.of<MedicineProvider>(context, listen: false);
    provider.markDoseAsTaken(dose.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${dose.medicineName} marked as TAKEN',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSnoozeOptionsModal(DoseModel dose) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.lightPurple,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.snooze_rounded, color: AppColors.primaryPurple, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Snooze Reminder',
                        style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${dose.medicineName} (${dose.dosage})',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildSnoozeTile(ctx, dose, 10, 'Snooze for 10 minutes'),
              const SizedBox(height: 10),
              _buildSnoozeTile(ctx, dose, 20, 'Snooze for 20 minutes'),
              const SizedBox(height: 10),
              _buildSnoozeTile(ctx, dose, 30, 'Snooze for 30 minutes'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSnoozeTile(BuildContext ctx, DoseModel dose, int minutes, String title) {
    return InkWell(
      onTap: () {
        Navigator.of(ctx).pop();
        final provider = Provider.of<MedicineProvider>(context, listen: false);
        provider.snoozeDoseById(dose.id, minutes);
        HapticFeedback.lightImpact();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${dose.medicineName} snoozed for $minutes minutes'),
            backgroundColor: AppColors.primaryPurple,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderColor),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.timer_outlined, size: 20, color: AppColors.primaryPurple),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showDoseDetailsPopup(DoseModel dose, MedicineModel? medicine) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.lightPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.medication_rounded, color: AppColors.primaryPurple, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dose.medicineName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    medicine?.disease ?? 'Scheduled Medication',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPopupInfoRow(Icons.healing_rounded, 'Dosage', '${dose.dosage} ${dose.unit}'),
            const SizedBox(height: 10),
            _buildPopupInfoRow(Icons.access_time_rounded, 'Scheduled', DateFormat('hh:mm a').format(dose.scheduledTime)),
            const SizedBox(height: 10),
            _buildPopupInfoRow(Icons.restaurant_rounded, 'Timing', dose.timing),
            const SizedBox(height: 10),
            _buildPopupInfoRow(Icons.repeat_rounded, 'Time of Day', dose.timeOfDay),
            if (dose.skipReason != null && dose.skipReason!.isNotEmpty) ...[
              const SizedBox(height: 10),
              _buildPopupInfoRow(Icons.info_outline_rounded, 'Note / Skip Reason', dose.skipReason!),
            ],
            const SizedBox(height: 16),
            Center(
              child: StatusChip.fromDoseStatus(dose.status, fontSize: 12, iconSize: 15),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('CLOSE', style: TextStyle(color: AppColors.textSecondary)),
          ),
          if (dose.status != DoseStatus.taken)
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _markDoseTaken(dose);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.successGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('MARK TAKEN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildPopupInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primaryPurple),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }

  // --- Filter Modal ---

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Text(
                    'Filter Schedule',
                    style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text('Filter by Time of Day:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['All', 'Morning', 'Afternoon', 'Evening', 'Night'].map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return ChoiceChip(
                        label: Text(
                          filter,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryPurple,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected ? AppColors.primaryPurple : AppColors.borderColor,
                          ),
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setModalState(() => _selectedFilter = filter);
                            setState(() => _selectedFilter = filter);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text('Sort Medications by:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ['Name', 'Time', 'Adherence'].map((sort) {
                      final isSelected = _selectedSort == sort;
                      return ChoiceChip(
                        label: Text(
                          sort,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryPurple,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected ? AppColors.primaryPurple : AppColors.borderColor,
                          ),
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setModalState(() => _selectedSort = sort);
                            setState(() => _selectedSort = sort);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Quick Add Bottom Sheet (FAB) ---

  void _showAddBottomSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Quick Actions',
                style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.lightPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryPurple, size: 24),
                ),
                title: const Text('Add New Medicine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                subtitle: const Text('Setup new medication, dosage, and schedules'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.of(ctx).pop();
                  context.push('/add-medicine');
                },
              ),
              const Divider(height: 1, color: AppColors.borderColor),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.statusTaken.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.alarm_add_rounded, color: AppColors.successGreen, size: 24),
                ),
                title: const Text('Add Quick Reminder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                subtitle: const Text('Log single dose reminder or water alarm'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Quick dose reminder activated'),
                      backgroundColor: AppColors.primaryPurple,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MedicineProvider>(context);
    final dayDoses = provider.getDosesForDate(_selectedDate);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // 1. Purple Gradient AppBar with Calendar & Filter Toggles
            _buildSliverAppBar(),

            // 2. Date Navigation Strip (Weekly 7 Days)
            SliverToBoxAdapter(
              child: _buildDateNavigationSection(),
            ),

            // 3. Optional Local Notifications Banner
            if (_showUpcomingBanner)
              SliverToBoxAdapter(
                child: _buildUpcomingNotificationBanner(provider),
              ),

            // 4. Tab Bar Header (Today's Schedule & All Medications)
            SliverToBoxAdapter(
              child: _buildTabBarSection(),
            ),
          ];
        },
        body: _isCalendarView
            ? _buildFullCalendarView(provider)
            : TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Today's Schedule Timeline View
                  _buildDailyTimelineTab(provider, dayDoses),

                  // Tab 2: All Medications Grid/List View
                  _buildAllMedicationsTab(provider),
                ],
              ),
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBottomSheet,
        backgroundColor: AppColors.primaryPurple,
        elevation: 6,
        shape: const CircleBorder(),
        tooltip: 'Add Medicine or Reminder',
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),

      // Bottom Navigation Bar matching Dashboard
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          if (index == 0) {
            context.go('/dashboard');
          } else if (index == 1) {
            context.push('/add-medicine');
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

  // --- 1. Sliver AppBar Widget ---

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primaryPurple,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF7C3AED), // Primary purple
              Color(0xFF6D28D9), // Darker purple
            ],
          ),
        ),
      ),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.filter_list_rounded, color: Colors.white, size: 18),
        ),
        tooltip: 'Filter by Time & Type',
        onPressed: _showFilterModal,
      ),
      title: Text(
        'My Schedule',
        style: AppTypography.heading2.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _isCalendarView
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isCalendarView ? Icons.view_agenda_rounded : Icons.calendar_month_rounded,
              color: _isCalendarView ? AppColors.primaryPurple : Colors.white,
              size: 18,
            ),
          ),
          tooltip: _isCalendarView ? 'Switch to Timeline' : 'Switch to Month Calendar',
          onPressed: () {
            setState(() {
              _isCalendarView = !_isCalendarView;
            });
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // --- 2. Date Navigation Strip ---

  Widget _buildDateNavigationSection() {
    final daysOfWeek = List.generate(7, (i) => _weekStartDate.add(Duration(days: i)));
    final monthYearTitle = DateFormat('MMMM yyyy').format(_weekStartDate);

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          // Month Header & Navigation Arrows
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                monthYearTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: _previousWeek,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.lightPurple.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.chevron_left_rounded, size: 20, color: AppColors.primaryPurple),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _nextWeek,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.lightPurple.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.primaryPurple),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 7 Horizontal Scrollable / Flexible Date Chips
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: daysOfWeek.map((date) {
              final isSelected = _isSameDay(date, _selectedDate);
              final isToday = _isSameDay(date, DateTime.now());
              final dayName = DateFormat('E').format(date).substring(0, 3); // Mon, Tue
              final dayNum = date.day.toString();

              return Semantics(
                label: '$dayName ${date.day}, ${isSelected ? "selected" : ""}',
                button: true,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 44,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryPurple
                          : (isToday ? AppColors.lightPurple : Colors.transparent),
                      borderRadius: BorderRadius.circular(16),
                      border: isSelected
                          ? Border.all(color: AppColors.primaryPurple, width: 1.5)
                          : (isToday
                              ? Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.4))
                              : Border.all(color: Colors.transparent)),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryPurple.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dayName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : (isToday ? AppColors.primaryPurple : AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dayNum,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : (isToday ? AppColors.primaryPurple : AppColors.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (isSelected)
                          Container(
                            width: 14,
                            height: 3,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          )
                        else
                          const SizedBox(height: 3),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- 3. Upcoming Notification Banner ---

  Widget _buildUpcomingNotificationBanner(MedicineProvider provider) {
    final nextMed = provider.medicines.isNotEmpty ? provider.medicines.first : null;
    if (nextMed == null) return const SizedBox.shrink();

    return Dismissible(
      key: const Key('upcoming_banner'),
      onDismissed: (_) => setState(() => _showUpcomingBanner = false),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF), // Soft Blue
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF3B82F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Upcoming Dose in 15 mins',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFF1E40AF),
                    ),
                  ),
                  Text(
                    '${nextMed.name} (${nextMed.dosageString}${nextMed.unitString})',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF3B82F6)),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                provider.markNextDoseTaken(nextMed.id);
                setState(() => _showUpcomingBanner = false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Take Now', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- 4. Tab Bar Header Section ---

  Widget _buildTabBarSection() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(14),
        ),
        child: TabBar(
          controller: _tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          indicator: BoxDecoration(
            color: AppColors.primaryPurple,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withValues(alpha: 0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          tabs: const [
            Tab(text: "Today's Schedule"),
            Tab(text: "All Medications"),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: Daily Timeline View ---

  Widget _buildDailyTimelineTab(MedicineProvider provider, List<DoseModel> dayDoses) {
    // Filter doses by time block if active
    var filtered = dayDoses;
    if (_selectedFilter != 'All') {
      filtered = filtered
          .where((d) => d.timeOfDay.toUpperCase() == _selectedFilter.toUpperCase())
          .toList();
    }

    if (filtered.isEmpty) {
      return _buildEmptyState(
        'No medications scheduled',
        'You have no scheduled doses for ${DateFormat("EEEE, dd MMM").format(_selectedDate)}.',
      );
    }

    // Group into Time Blocks: MORNING, AFTERNOON, EVENING, NIGHT
    final morning = filtered.where((d) => d.timeOfDay.toUpperCase() == 'MORNING').toList();
    final afternoon = filtered.where((d) => d.timeOfDay.toUpperCase() == 'AFTERNOON').toList();
    final evening = filtered.where((d) => d.timeOfDay.toUpperCase() == 'EVENING').toList();
    final night = filtered.where((d) => d.timeOfDay.toUpperCase() == 'NIGHT').toList();

    return RefreshIndicator(
      onRefresh: () => provider.refreshData(),
      color: AppColors.primaryPurple,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        children: [
          if (morning.isNotEmpty) _buildTimeBlockSection('MORNING', Icons.wb_sunny_rounded, const Color(0xFFF59E0B), morning, provider),
          if (afternoon.isNotEmpty) _buildTimeBlockSection('AFTERNOON', Icons.wb_twilight_rounded, const Color(0xFF3B82F6), afternoon, provider),
          if (evening.isNotEmpty) _buildTimeBlockSection('EVENING', Icons.nights_stay_rounded, const Color(0xFF8B5CF6), evening, provider),
          if (night.isNotEmpty) _buildTimeBlockSection('NIGHT', Icons.bedtime_rounded, const Color(0xFF6366F1), night, provider),
        ],
      ),
    );
  }

  Widget _buildTimeBlockSection(
    String title,
    IconData icon,
    Color blockColor,
    List<DoseModel> doses,
    MedicineProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Time Block Header
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: blockColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: blockColor, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: blockColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${doses.length} ${doses.length == 1 ? "dose" : "doses"}',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Divider(color: AppColors.borderColor, thickness: 1)),
            ],
          ),
        ),

        // Timeline Medication Cards with Vertical Connecting Line
        ...List.generate(doses.length, (index) {
          final dose = doses[index];
          final isLast = index == doses.length - 1;
          final med = provider.getMedicineById(dose.medicineId);

          return _buildTimelineDoseCard(dose, med, isLast);
        }),
      ],
    );
  }

  Widget _buildTimelineDoseCard(DoseModel dose, MedicineModel? medicine, bool isLast) {
    final formattedTime = DateFormat('hh:mm a').format(dose.scheduledTime);

    Color dotColor = AppColors.primaryPurple;
    if (dose.isTaken()) dotColor = AppColors.successGreen;
    if (dose.isMissed()) dotColor = AppColors.errorRed;
    if (dose.isSnoozed()) dotColor = AppColors.warningYellow;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vertical timeline line with dot marker
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: dotColor.withValues(alpha: 0.4),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.borderColor,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Swipeable Medication Card (Swipe Left = Mark Taken, Swipe Right = Snooze)
          Expanded(
            child: Dismissible(
              key: Key('dose_${dose.id}'),
              direction: DismissDirection.horizontal,
              background: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.warningYellow,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.snooze_rounded, color: Colors.white),
                    SizedBox(width: 8),
                    Text('Snooze', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              secondaryBackground: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.successGreen,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.centerRight,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('Mark Taken', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    SizedBox(width: 8),
                    Icon(Icons.check_circle_rounded, color: Colors.white),
                  ],
                ),
              ),
              confirmDismiss: (direction) async {
                if (direction == DismissDirection.endToStart) {
                  // Swipe Left -> Mark as taken
                  _markDoseTaken(dose);
                  return false;
                } else {
                  // Swipe Right -> Snooze modal
                  _showSnoozeOptionsModal(dose);
                  return false;
                }
              },
              child: GestureDetector(
                onLongPress: () => _showDoseDetailsPopup(dose, medicine),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: dose.isTaken()
                          ? AppColors.statusTaken.border
                          : AppColors.borderColor,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Category-coded Pill Icon
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.lightPurple.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.medication_liquid_rounded,
                          color: AppColors.primaryPurple,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Name, Dosage & Time
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dose.medicineName,
                              style: AppTypography.medicineName.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${dose.dosage} • ${dose.timing}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              formattedTime,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Status Indicator Badge
                      StatusChip.fromDoseStatus(dose.status),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: All Medications Tab (Grid & List View) ---

  Widget _buildAllMedicationsTab(MedicineProvider provider) {
    var list = provider.medicines.where((m) =>
        m.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (m.disease?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)).toList();

    // Sort list
    if (_selectedSort == 'Name') {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else if (_selectedSort == 'Adherence') {
      list.sort((a, b) => provider.calculateAdherence(b.id).compareTo(provider.calculateAdherence(a.id)));
    }

    return Column(
      children: [
        // Search & View Toggle Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search medications or diseases...',
                    hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryPurple, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.borderColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Grid / List View Toggle
              IconButton.filled(
                onPressed: () => setState(() => _isGridView = !_isGridView),
                icon: Icon(_isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.borderColor),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Medication List / Grid Content
        Expanded(
          child: list.isEmpty
              ? _buildEmptyState(
                  'No medicines found',
                  _searchQuery.isNotEmpty
                      ? 'No matches for "$_searchQuery". Try another keyword.'
                      : 'You have not added any medications yet.',
                )
              : RefreshIndicator(
                  onRefresh: () => provider.refreshData(),
                  color: AppColors.primaryPurple,
                  child: _isGridView
                      ? GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 175,
                          ),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            return _buildMedicineGridCard(list[index], provider);
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            return _buildMedicineListCard(list[index], provider);
                          },
                        ),
                ),
        ),
      ],
    );
  }

  Widget _buildMedicineGridCard(MedicineModel med, MedicineProvider provider) {
    final adherence = (provider.calculateAdherence(med.id) * 100).toInt();
    final remainingDays = med.getDaysRemaining();

    return InkWell(
      onTap: () => context.push('/medicine/${med.id}'),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: med.isActive ? AppColors.primaryPurple.withValues(alpha: 0.3) : AppColors.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.lightPurple,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.medication_rounded, color: AppColors.primaryPurple, size: 18),
                ),
                // Adherence Circular Gauge
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        value: adherence / 100,
                        strokeWidth: 3,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          adherence >= 80 ? AppColors.successGreen : AppColors.warningYellow,
                        ),
                      ),
                    ),
                    Text(
                      '$adherence%',
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${med.dosageString}${med.unitString}',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.lightPurple.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                remainingDays != null ? '$remainingDays days left' : 'Ongoing',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryPurple),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicineListCard(MedicineModel med, MedicineProvider provider) {
    final adherence = (provider.calculateAdherence(med.id) * 100).toInt();
    final remainingDays = med.getDaysRemaining();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: med.isActive ? AppColors.primaryPurple.withValues(alpha: 0.3) : AppColors.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        onTap: () => context.push('/medicine/${med.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.lightPurple,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.medication_rounded, color: AppColors.primaryPurple, size: 22),
        ),
        title: Text(
          med.getDisplayName(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text(
          '${med.disease ?? "General"} • ${remainingDays != null ? "$remainingDays days left" : "Ongoing"}',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    value: adherence / 100,
                    strokeWidth: 3.5,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      adherence >= 80 ? AppColors.successGreen : AppColors.warningYellow,
                    ),
                  ),
                ),
                Text(
                  '$adherence%',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  // --- 6. Full Month Calendar View ---

  Widget _buildFullCalendarView(MedicineProvider provider) {
    final firstDayOfMonth = DateTime(_calendarMonth.year, _calendarMonth.month, 1);
    final daysInMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1, 0).day;
    final startingWeekday = firstDayOfMonth.weekday; // 1 = Mon, 7 = Sun

    final monthTitle = DateFormat('MMMM yyyy').format(_calendarMonth);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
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
          children: [
            // Month Header & Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  monthTitle,
                  style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, color: AppColors.primaryPurple),
                      onPressed: _previousMonth,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, color: AppColors.primaryPurple),
                      onPressed: _nextMonth,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Weekday Labels Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d) {
                return SizedBox(
                  width: 38,
                  child: Center(
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),

            // Calendar Days Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: (startingWeekday - 1) + daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, index) {
                if (index < startingWeekday - 1) {
                  return const SizedBox.shrink();
                }

                final dayNumber = index - (startingWeekday - 1) + 1;
                final date = DateTime(_calendarMonth.year, _calendarMonth.month, dayNumber);
                final isSelected = _isSameDay(date, _selectedDate);
                final isToday = _isSameDay(date, DateTime.now());
                final adherenceRate = provider.getDayAdherenceRate(date);

                Color indicatorColor = Colors.transparent;
                if (adherenceRate >= 0.8) {
                  indicatorColor = AppColors.successGreen;
                } else if (adherenceRate >= 0.4) {
                  indicatorColor = AppColors.warningYellow;
                } else {
                  indicatorColor = AppColors.errorRed;
                }

                return InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedDate = date;
                      _isCalendarView = false; // Return to timeline for selected day
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryPurple
                          : (isToday ? AppColors.lightPurple : Colors.grey.shade50),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: AppColors.primaryPurple, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : (isToday ? AppColors.primaryPurple : AppColors.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : indicatorColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.borderColor),
            const SizedBox(height: 12),

            // Heatmap Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem(AppColors.successGreen, 'Completed'),
                _buildLegendItem(AppColors.warningYellow, 'Partial'),
                _buildLegendItem(AppColors.errorRed, 'Missed'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // --- Empty State Widget ---

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lightPurple.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.event_available_rounded, size: 48, color: AppColors.primaryPurple),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: AppTypography.heading3.copyWith(fontWeight: FontWeight.bold, fontSize: 17),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.push('/add-medicine'),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Add your first medicine', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

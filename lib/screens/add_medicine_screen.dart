import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicine_model.dart';
import '../providers/medicine_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

/// Screen for adding or editing a medicine with form validation, frequency choice chips,
/// timing radios, reminder time picker, and local storage.
class AddMedicineScreen extends StatefulWidget {
  final MedicineModel? medicineToEdit;

  const AddMedicineScreen({super.key, this.medicineToEdit});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _diseaseController = TextEditingController();
  final _dosageController = TextEditingController();
  final _notesController = TextEditingController();

  // Selections
  String _selectedUnit = 'mg';
  final List<String> _unitOptions = ['mg', 'mcg', 'ml', 'tablet', 'capsule'];

  String _selectedFrequency = 'Daily';
  final List<String> _frequencyOptions = [
    'Daily',
    'Alternate days',
    'Weekly',
    'Custom'
  ];

  final Map<String, bool> _selectedDays = {
    'Mon': true,
    'Tue': true,
    'Wed': true,
    'Thu': true,
    'Fri': true,
    'Sat': true,
    'Sun': true,
  };

  TimingType _selectedTiming = TimingType.afterFood;

  bool _isReminderEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.medicineToEdit != null) {
      final med = widget.medicineToEdit!;
      _nameController.text = med.name;
      _diseaseController.text = med.disease ?? '';
      _dosageController.text = med.dosageString;
      _notesController.text = med.notes ?? '';
      _selectedUnit = _unitOptions.contains(med.unitString) ? med.unitString : 'mg';
      _selectedTiming = med.timing;
      if (med.frequency == FrequencyType.alternate) {
        _selectedFrequency = 'Alternate days';
      } else if (med.frequency == FrequencyType.weekly) {
        _selectedFrequency = 'Weekly';
      } else if (med.frequency == FrequencyType.custom) {
        _selectedFrequency = 'Custom';
      } else {
        _selectedFrequency = 'Daily';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _diseaseController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<bool> _showDiscardDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Discard changes?',
          style: AppTypography.heading3.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to discard your medicine entry? Unsaved changes will be lost.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'CANCEL',
              style: AppTypography.buttonText.copyWith(
                color: AppColors.textSecondary,
                fontSize: 14,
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
            ),
            child: Text(
              'DISCARD',
              style: AppTypography.buttonText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _selectReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryPurple,
              onPrimary: AppColors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _reminderTime = picked;
      });
    }
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate network / storage delay
      await Future.delayed(const Duration(milliseconds: 600));

      final isEditing = widget.medicineToEdit != null;
      final uniqueId = isEditing
          ? widget.medicineToEdit!.id
          : 'med_${DateTime.now().millisecondsSinceEpoch}_${(1000 + (DateTime.now().microsecond % 9000))}';

      // Map frequency string to enum
      FrequencyType freqEnum = FrequencyType.daily;
      if (_selectedFrequency == 'Alternate days') {
        freqEnum = FrequencyType.alternate;
      } else if (_selectedFrequency == 'Weekly') {
        freqEnum = FrequencyType.weekly;
      } else if (_selectedFrequency == 'Custom') {
        freqEnum = FrequencyType.custom;
      }

      // Map selected week days to integer list [1..7]
      const dayIndexMap = {
        'Mon': 1,
        'Tue': 2,
        'Wed': 3,
        'Thu': 4,
        'Fri': 5,
        'Sat': 6,
        'Sun': 7,
      };
      final activeDaysIndices = _selectedDays.entries
          .where((e) => e.value)
          .map((e) => dayIndexMap[e.key] ?? 1)
          .toList();

      final parsedDosage =
          double.tryParse(_dosageController.text.trim()) ?? 500.0;
      final unitEnum = DosageUnit.fromString(_selectedUnit);

      final now = DateTime.now();
      final medicine = MedicineModel(
        id: uniqueId,
        name: _nameController.text.trim(),
        disease: _diseaseController.text.trim().isEmpty
            ? 'General Health'
            : _diseaseController.text.trim(),
        dosage: parsedDosage,
        unit: unitEnum,
        frequency: freqEnum,
        customDays: activeDaysIndices,
        timing: _selectedTiming,
        times: [_reminderTime],
        startDate: isEditing ? widget.medicineToEdit!.startDate : now,
        notes: _notesController.text.trim(),
        reminderEnabled: _isReminderEnabled,
        reminderTime: _reminderTime,
        createdAt: isEditing ? widget.medicineToEdit!.createdAt : now,
        updatedAt: now,
        isActive: true,
      );

      // Save locally to Provider and SharedPreferences
      if (!mounted) return;
      final provider = Provider.of<MedicineProvider>(context, listen: false);
      if (isEditing) {
        provider.updateMedicine(medicine);
      } else {
        provider.addMedicine(medicine);
      }

      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getStringList('local_medicines') ?? [];
      if (!existing.contains(uniqueId)) {
        existing.add(uniqueId);
        await prefs.setStringList('local_medicines', existing);
      }

      if (!mounted) return;

      // Show animated success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isEditing
                      ? '${medicine.name} updated successfully!'
                      : '${medicine.name} saved successfully!',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.primaryPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );

      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving medicine: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTimingOption(TimingType type, String title, IconData icon) {
    final isSelected = _selectedTiming == type;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTiming = type;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppColors.primaryPurple : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primaryPurple : AppColors.textPrimary,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color:
                  isSelected ? AppColors.primaryPurple : AppColors.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _showDiscardDialog();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primaryPurple,
          elevation: 0,
          leading: Hero(
            tag: 'back_arrow',
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () async {
                final shouldPop = await _showDiscardDialog();
                if (shouldPop && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          title: Text(
            widget.medicineToEdit != null ? 'Edit medicine' : 'Add medicine',
            style: AppTypography.heading2.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Medicine Name Field
                  Text(
                    'Medicine name *',
                    style: AppTypography.labelText.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Paracetamol',
                      prefixIcon: const Icon(
                        Icons.medication_rounded,
                        color: AppColors.primaryPurple,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Medicine name is required';
                      }
                      if (value.trim().length < 2) {
                        return 'Name must be at least 2 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // 2. Disease / Condition Field
                  Text(
                    'Disease / Condition (optional)',
                    style: AppTypography.labelText.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _diseaseController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Fever, Hypertension',
                      prefixIcon: const Icon(
                        Icons.medical_services_outlined,
                        color: AppColors.primaryPurple,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 3. Dosage + Unit Dropdown
                  Text(
                    'Dosage & Unit *',
                    style: AppTypography.labelText.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _dosageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: 'e.g. 500',
                            prefixIcon: const Icon(
                              Icons.speed_rounded,
                              color: AppColors.primaryPurple,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter dosage';
                            }
                            if (double.tryParse(value.trim()) == null) {
                              return 'Numbers only';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedUnit,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          items: _unitOptions
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(
                                    u,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedUnit = val;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 4. Frequency Section using ChoiceChip Grid (2x2)
                  Text(
                    'Frequency',
                    style: AppTypography.labelText.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _frequencyOptions.map((freq) {
                      final isSelected = _selectedFrequency == freq;
                      return SizedBox(
                        width: (MediaQuery.of(context).size.width - 50) / 2,
                        child: ChoiceChip(
                          label: Center(
                            child: Text(
                              freq,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primaryPurple,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.primaryPurple
                                  : AppColors.borderColor,
                            ),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedFrequency = freq;
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),

                  // Show Day Checkboxes if Custom or Weekly selected
                  if (_selectedFrequency == 'Custom' ||
                      _selectedFrequency == 'Weekly') ...[
                    const SizedBox(height: 14),
                    Text(
                      'Select Days:',
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: _selectedDays.keys.map((day) {
                        final isChecked = _selectedDays[day] ?? false;
                        return FilterChip(
                          label: Text(day),
                          selected: isChecked,
                          selectedColor: AppColors.primaryPurple,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isChecked
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          onSelected: (val) {
                            setState(() {
                              _selectedDays[day] = val;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // 5. Timing Section
                  Text(
                    'Timing',
                    style: AppTypography.labelText.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderColor),
                    ),
                    child: Column(
                      children: [
                        _buildTimingOption(
                          TimingType.beforeFood,
                          'Before food',
                          Icons.restaurant,
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        _buildTimingOption(
                          TimingType.afterFood,
                          'After food',
                          Icons.dinner_dining,
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        _buildTimingOption(
                          TimingType.noRelation,
                          'Empty stomach',
                          Icons.no_food_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 6. Reminder Toggle with Time Picker
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderColor),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.alarm_rounded,
                                    color: AppColors.primaryPurple),
                                SizedBox(width: 10),
                                Text(
                                  'Set Daily Reminder',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            Switch.adaptive(
                              value: _isReminderEnabled,
                              activeTrackColor: AppColors.primaryPurple,
                              onChanged: (val) {
                                setState(() {
                                  _isReminderEnabled = val;
                                });
                              },
                            ),
                          ],
                        ),
                        if (_isReminderEnabled) ...[
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: _selectReminderTime,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lightPurple,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Reminder Time:',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryPurple,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        _reminderTime.format(context),
                                        style: AppTypography.heading3.copyWith(
                                          color: AppColors.primaryPurple,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.edit_calendar_rounded,
                                        size: 18,
                                        color: AppColors.primaryPurple,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 7. Notes Text Field (Optional)
                  Text(
                    'Notes / Special instructions (optional)',
                    style: AppTypography.labelText.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText:
                          'e.g. Take with a full glass of water, do not crush',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 8. Large Rounded SAVE MEDICINE Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveMedicine,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shadowColor: AppColors.purpleShadow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              'SAVE MEDICINE',
                              style: AppTypography.buttonText.copyWith(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


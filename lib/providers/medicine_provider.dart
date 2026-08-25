import 'package:flutter/material.dart';

import '../models/dose_model.dart';
import '../models/medicine_model.dart';

class MedicineProvider extends ChangeNotifier {
  final List<MedicineModel> _medicines = [];
  final List<DoseModel> _todayDoses = [];
  final List<DoseModel> _doseHistory = [];

  List<MedicineModel> get medicines => List.unmodifiable(_medicines);
  List<DoseModel> get todayDoses => List.unmodifiable(_todayDoses);
  List<DoseModel> get doseHistory => List.unmodifiable(_doseHistory);

  MedicineProvider() {
    _initMockData();
  }

  void _initMockData() {
    final now = DateTime.now();

    final med1 = MedicineModel(
      id: 'med_1',
      name: 'Amoxicillin',
      disease: 'Bacterial Infection',
      dosage: 500.0,
      unit: DosageUnit.mg,
      frequency: FrequencyType.daily,
      timing: TimingType.after_food,
      times: const [
        TimeOfDay(hour: 8, minute: 0),
        TimeOfDay(hour: 20, minute: 0),
      ],
      startDate: now.subtract(const Duration(days: 2)),
      endDate: now.add(const Duration(days: 5)),
      createdAt: now.subtract(const Duration(days: 2)),
      updatedAt: now.subtract(const Duration(days: 2)),
    );

    final med2 = MedicineModel(
      id: 'med_2',
      name: 'Metformin',
      disease: 'Type 2 Diabetes',
      dosage: 800.0,
      unit: DosageUnit.mg,
      frequency: FrequencyType.daily,
      timing: TimingType.before_food,
      times: const [
        TimeOfDay(hour: 9, minute: 30),
        TimeOfDay(hour: 13, minute: 0),
        TimeOfDay(hour: 18, minute: 30),
      ],
      startDate: now.subtract(const Duration(days: 30)),
      createdAt: now.subtract(const Duration(days: 30)),
      updatedAt: now.subtract(const Duration(days: 30)),
    );

    final med3 = MedicineModel(
      id: 'med_3',
      name: 'Atorvastatin',
      disease: 'Cholesterol',
      dosage: 20.0,
      unit: DosageUnit.mg,
      frequency: FrequencyType.daily,
      timing: TimingType.after_food,
      times: const [
        TimeOfDay(hour: 21, minute: 30),
      ],
      startDate: now.subtract(const Duration(days: 15)),
      createdAt: now.subtract(const Duration(days: 15)),
      updatedAt: now.subtract(const Duration(days: 15)),
    );

    _medicines.addAll([med1, med2, med3]);

    // Initial mock 5 doses today (3 taken, 1 pending, 1 missed)
    _todayDoses.addAll([
      DoseModel(
        id: 'dose_1',
        medicineId: 'med_1',
        medicineName: 'Amoxicillin',
        dosage: '500mg',
        unit: 'mg',
        scheduledDate: now,
        scheduledTime: DateTime(now.year, now.month, now.day, 8, 0),
        timeOfDay: 'MORNING',
        timing: 'After Food',
        status: DoseStatus.taken,
        takenAt: DateTime(now.year, now.month, now.day, 8, 15),
      ),
      DoseModel(
        id: 'dose_1_night',
        medicineId: 'med_1',
        medicineName: 'Amoxicillin',
        dosage: '500mg',
        unit: 'mg',
        scheduledDate: now,
        scheduledTime: DateTime(now.year, now.month, now.day, 20, 0),
        timeOfDay: 'NIGHT',
        timing: 'After Food',
        status: DoseStatus.pending,
      ),
      DoseModel(
        id: 'dose_2',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: now,
        scheduledTime: DateTime(now.year, now.month, now.day, 9, 30),
        timeOfDay: 'MORNING',
        timing: 'Before Food',
        status: DoseStatus.taken,
        takenAt: DateTime(now.year, now.month, now.day, 9, 35),
      ),
      DoseModel(
        id: 'dose_3',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: now,
        scheduledTime: DateTime(now.year, now.month, now.day, 13, 0),
        timeOfDay: 'AFTERNOON',
        timing: 'Before Food',
        status: DoseStatus.taken,
        takenAt: DateTime(now.year, now.month, now.day, 13, 10),
      ),
      DoseModel(
        id: 'dose_4',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: now,
        scheduledTime: DateTime(now.year, now.month, now.day, 18, 30),
        timeOfDay: 'EVENING',
        timing: 'Before Food',
        status: DoseStatus.pending,
      ),
      DoseModel(
        id: 'dose_5',
        medicineId: 'med_3',
        medicineName: 'Atorvastatin',
        dosage: '20mg',
        unit: 'mg',
        scheduledDate: now,
        scheduledTime: DateTime(now.year, now.month, now.day, 21, 30),
        timeOfDay: 'NIGHT',
        timing: 'After Food',
        status: DoseStatus.pending,
      ),
    ]);

    // Populate historical records for comprehensive history view
    final yesterday = now.subtract(const Duration(days: 1));
    final twoDaysAgo = now.subtract(const Duration(days: 2));
    final threeDaysAgo = now.subtract(const Duration(days: 3));
    final fourDaysAgo = now.subtract(const Duration(days: 4));
    final fiveDaysAgo = now.subtract(const Duration(days: 5));

    _doseHistory.addAll([
      // Today entries
      ..._todayDoses,

      // Yesterday entries
      DoseModel(
        id: 'hist_y1_med1',
        medicineId: 'med_1',
        medicineName: 'Amoxicillin',
        dosage: '500mg',
        unit: 'mg',
        scheduledDate: yesterday,
        scheduledTime: DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 0),
        timeOfDay: 'MORNING',
        timing: 'After Food',
        status: DoseStatus.taken,
        takenAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 10),
      ),
      DoseModel(
        id: 'hist_y2_med1',
        medicineId: 'med_1',
        medicineName: 'Amoxicillin',
        dosage: '500mg',
        unit: 'mg',
        scheduledDate: yesterday,
        scheduledTime: DateTime(yesterday.year, yesterday.month, yesterday.day, 20, 0),
        timeOfDay: 'NIGHT',
        timing: 'After Food',
        status: DoseStatus.taken,
        takenAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 20, 25),
      ),
      DoseModel(
        id: 'hist_y1_med2',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: yesterday,
        scheduledTime: DateTime(yesterday.year, yesterday.month, yesterday.day, 9, 30),
        timeOfDay: 'MORNING',
        timing: 'Before Food',
        status: DoseStatus.taken,
        takenAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 9, 40),
      ),
      DoseModel(
        id: 'hist_y2_med2',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: yesterday,
        scheduledTime: DateTime(yesterday.year, yesterday.month, yesterday.day, 13, 0),
        timeOfDay: 'AFTERNOON',
        timing: 'Before Food',
        status: DoseStatus.missed,
        skipReason: 'Forgot while traveling',
      ),
      DoseModel(
        id: 'hist_y1_med3',
        medicineId: 'med_3',
        medicineName: 'Atorvastatin',
        dosage: '20mg',
        unit: 'mg',
        scheduledDate: yesterday,
        scheduledTime: DateTime(yesterday.year, yesterday.month, yesterday.day, 21, 30),
        timeOfDay: 'NIGHT',
        timing: 'After Food',
        status: DoseStatus.taken,
        takenAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 21, 35),
      ),

      // Older entries (2 days ago)
      DoseModel(
        id: 'hist_2d_med1',
        medicineId: 'med_1',
        medicineName: 'Amoxicillin',
        dosage: '500mg',
        unit: 'mg',
        scheduledDate: twoDaysAgo,
        scheduledTime: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 8, 0),
        timeOfDay: 'MORNING',
        timing: 'After Food',
        status: DoseStatus.taken,
        takenAt: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 8, 05),
      ),
      DoseModel(
        id: 'hist_2d_night_med1',
        medicineId: 'med_1',
        medicineName: 'Amoxicillin',
        dosage: '500mg',
        unit: 'mg',
        scheduledDate: twoDaysAgo,
        scheduledTime: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 20, 0),
        timeOfDay: 'NIGHT',
        timing: 'After Food',
        status: DoseStatus.taken,
        takenAt: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 20, 15),
      ),
      DoseModel(
        id: 'hist_2d_med2',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: twoDaysAgo,
        scheduledTime: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 9, 30),
        timeOfDay: 'MORNING',
        timing: 'Before Food',
        status: DoseStatus.taken,
        takenAt: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 9, 30),
      ),
      DoseModel(
        id: 'hist_3d_med2',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: threeDaysAgo,
        scheduledTime: DateTime(threeDaysAgo.year, threeDaysAgo.month, threeDaysAgo.day, 9, 30),
        timeOfDay: 'MORNING',
        timing: 'Before Food',
        status: DoseStatus.taken,
        takenAt: DateTime(threeDaysAgo.year, threeDaysAgo.month, threeDaysAgo.day, 9, 35),
      ),
      DoseModel(
        id: 'hist_4d_med2',
        medicineId: 'med_2',
        medicineName: 'Metformin',
        dosage: '800mg',
        unit: 'mg',
        scheduledDate: fourDaysAgo,
        scheduledTime: DateTime(fourDaysAgo.year, fourDaysAgo.month, fourDaysAgo.day, 9, 30),
        timeOfDay: 'MORNING',
        timing: 'Before Food',
        status: DoseStatus.missed,
        skipReason: 'Doctor advised fasting',
      ),
      DoseModel(
        id: 'hist_5d_med3',
        medicineId: 'med_3',
        medicineName: 'Atorvastatin',
        dosage: '20mg',
        unit: 'mg',
        scheduledDate: fiveDaysAgo,
        scheduledTime: DateTime(fiveDaysAgo.year, fiveDaysAgo.month, fiveDaysAgo.day, 21, 30),
        timeOfDay: 'NIGHT',
        timing: 'After Food',
        status: DoseStatus.taken,
        takenAt: DateTime(fiveDaysAgo.year, fiveDaysAgo.month, fiveDaysAgo.day, 21, 45),
      ),
    ]);
  }

  int get takenDosesCount =>
      _todayDoses.where((d) => d.status == DoseStatus.taken).length;
  int get totalDosesCount => _todayDoses.length;

  MedicineModel? getMedicineById(String id) {
    try {
      return _medicines.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshData() async {
    await Future.delayed(const Duration(milliseconds: 800));
    notifyListeners();
  }

  void addMedicine(MedicineModel medicine) {
    _medicines.add(medicine);
    notifyListeners();
  }

  void updateMedicine(MedicineModel medicine) {
    final index = _medicines.indexWhere((m) => m.id == medicine.id);
    if (index != -1) {
      _medicines[index] = medicine;
      notifyListeners();
    }
  }

  void deleteMedicine(String id) {
    _medicines.removeWhere((m) => m.id == id);
    _todayDoses.removeWhere((d) => d.medicineId == id);
    _doseHistory.removeWhere((d) => d.medicineId == id);
    notifyListeners();
  }

  void toggleDoseStatus(String doseId) {
    final index = _todayDoses.indexWhere((d) => d.id == doseId);
    if (index != -1) {
      final current = _todayDoses[index];
      DoseStatus nextStatus;
      if (current.status == DoseStatus.pending) {
        nextStatus = DoseStatus.taken;
      } else if (current.status == DoseStatus.taken) {
        nextStatus = DoseStatus.missed;
      } else {
        nextStatus = DoseStatus.pending;
      }
      _todayDoses[index] = current.copyWith(
        status: nextStatus,
        takenAt: nextStatus == DoseStatus.taken ? DateTime.now() : null,
      );

      final histIndex = _doseHistory.indexWhere((d) => d.id == doseId);
      if (histIndex != -1) {
        _doseHistory[histIndex] = _todayDoses[index];
      }
      notifyListeners();
    }
  }

  DoseModel? getNextDoseForMedicine(String medicineId) {
    final pendingDoses = _todayDoses
        .where((d) => d.medicineId == medicineId && (d.isPending() || d.isSnoozed()))
        .toList();
    if (pendingDoses.isNotEmpty) {
      pendingDoses.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
      return pendingDoses.first;
    }
    return null;
  }

  void markNextDoseTaken(String medicineId) {
    final dose = getNextDoseForMedicine(medicineId);
    if (dose != null) {
      final index = _todayDoses.indexWhere((d) => d.id == dose.id);
      if (index != -1) {
        final updated = dose.markTaken(DateTime.now());
        _todayDoses[index] = updated;

        final histIndex = _doseHistory.indexWhere((d) => d.id == dose.id);
        if (histIndex != -1) {
          _doseHistory[histIndex] = updated;
        } else {
          _doseHistory.insert(0, updated);
        }
        notifyListeners();
      }
    } else {
      // Create and log an on-demand taken dose
      final med = getMedicineById(medicineId);
      if (med != null) {
        final now = DateTime.now();
        final newDose = DoseModel(
          id: 'dose_taken_${now.millisecondsSinceEpoch}',
          medicineId: medicineId,
          medicineName: med.name,
          dosage: '${med.dosageString}${med.unitString}',
          unit: med.unitString,
          scheduledDate: now,
          scheduledTime: now,
          timeOfDay: 'NOW',
          timing: med.timing == TimingType.beforeFood ? 'Before Food' : 'After Food',
          status: DoseStatus.taken,
          takenAt: now,
        );
        _todayDoses.add(newDose);
        _doseHistory.insert(0, newDose);
        notifyListeners();
      }
    }
  }

  List<DoseModel> getDosesForDate(DateTime date) {
    final list = _doseHistory.where((d) =>
        d.scheduledDate.year == date.year &&
        d.scheduledDate.month == date.month &&
        d.scheduledDate.day == date.day).toList();

    if (list.isNotEmpty) {
      list.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
      return list;
    }

    // If no existing logged entries, generate active doses for this date
    final generated = <DoseModel>[];
    for (final med in _medicines.where((m) => m.isActive)) {
      if (med.endDate != null && date.isAfter(med.endDate!)) continue;
      if (date.isBefore(DateTime(med.startDate.year, med.startDate.month, med.startDate.day))) continue;

      bool matches = false;
      if (med.frequency == FrequencyType.daily) {
        matches = true;
      } else if (med.frequency == FrequencyType.alternate) {
        matches = (date.difference(med.startDate).inDays % 2 == 0);
      } else if (med.frequency == FrequencyType.weekly) {
        matches = med.customDays.isEmpty || med.customDays.contains(date.weekday);
      } else if (med.frequency == FrequencyType.custom) {
        matches = true;
      }

      if (matches) {
        for (final t in med.times) {
          final slotName = t.hour < 12
              ? 'MORNING'
              : (t.hour < 17
                  ? 'AFTERNOON'
                  : (t.hour < 21 ? 'EVENING' : 'NIGHT'));

          final scheduledDt = DateTime(date.year, date.month, date.day, t.hour, t.minute);
          final isPast = DateTime.now().isAfter(scheduledDt);

          final dose = DoseModel(
            id: 'gen_${med.id}_${date.year}_${date.month}_${date.day}_${t.hour}_${t.minute}',
            medicineId: med.id,
            medicineName: med.name,
            dosage: '${med.dosageString}${med.unitString}',
            unit: med.unitString,
            scheduledDate: date,
            scheduledTime: scheduledDt,
            timeOfDay: slotName,
            timing: med.timing == TimingType.before_food
                ? 'Before Food'
                : (med.timing == TimingType.empty_stomach
                    ? 'Empty Stomach'
                    : (med.timing == TimingType.with_food ? 'With Food' : 'After Food')),
            status: isPast ? DoseStatus.taken : DoseStatus.pending,
            takenAt: isPast ? scheduledDt : null,
          );
          generated.add(dose);
        }
      }
    }

    generated.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    return generated;
  }

  void markDoseAsTaken(String doseId, [DateTime? takenTime]) {
    final now = takenTime ?? DateTime.now();

    // Check today doses
    final todayIdx = _todayDoses.indexWhere((d) => d.id == doseId);
    if (todayIdx != -1) {
      _todayDoses[todayIdx] = _todayDoses[todayIdx].markTaken(now);
    }

    // Check history
    final histIdx = _doseHistory.indexWhere((d) => d.id == doseId);
    if (histIdx != -1) {
      _doseHistory[histIdx] = _doseHistory[histIdx].markTaken(now);
    } else {
      // Find from today or create
      if (todayIdx != -1) {
        _doseHistory.insert(0, _todayDoses[todayIdx]);
      }
    }
    notifyListeners();
  }

  void snoozeDoseById(String doseId, int minutes) {
    final todayIdx = _todayDoses.indexWhere((d) => d.id == doseId);
    if (todayIdx != -1) {
      _todayDoses[todayIdx] = _todayDoses[todayIdx].snooze(minutes);
    }

    final histIdx = _doseHistory.indexWhere((d) => d.id == doseId);
    if (histIdx != -1) {
      _doseHistory[histIdx] = _doseHistory[histIdx].snooze(minutes);
    }
    notifyListeners();
  }

  void markDoseAsMissed(String doseId, [String? reason]) {
    final todayIdx = _todayDoses.indexWhere((d) => d.id == doseId);
    if (todayIdx != -1) {
      _todayDoses[todayIdx] = _todayDoses[todayIdx].markMissed(reason);
    }

    final histIdx = _doseHistory.indexWhere((d) => d.id == doseId);
    if (histIdx != -1) {
      _doseHistory[histIdx] = _doseHistory[histIdx].markMissed(reason);
    }
    notifyListeners();
  }

  double getDayAdherenceRate(DateTime date) {
    final doses = getDosesForDate(date);
    if (doses.isEmpty) return 1.0;
    final taken = doses.where((d) => d.isTaken()).length;
    return taken / doses.length;
  }

  void snoozeNextDose(String medicineId, int minutes) {
    final dose = getNextDoseForMedicine(medicineId);
    if (dose != null) {
      final index = _todayDoses.indexWhere((d) => d.id == dose.id);
      if (index != -1) {
        final updated = dose.snooze(minutes);
        _todayDoses[index] = updated;
        notifyListeners();
      }
    }
  }

  void skipNextDose(String medicineId, String reason) {
    final dose = getNextDoseForMedicine(medicineId);
    if (dose != null) {
      final index = _todayDoses.indexWhere((d) => d.id == dose.id);
      if (index != -1) {
        final updated = dose.markMissed(reason);
        _todayDoses[index] = updated;

        final histIndex = _doseHistory.indexWhere((d) => d.id == dose.id);
        if (histIndex != -1) {
          _doseHistory[histIndex] = updated;
        } else {
          _doseHistory.insert(0, updated);
        }
        notifyListeners();
      }
    }
  }

  List<DoseModel> getHistoryForMedicine(String medicineId, {DateTimeRange? range, String? filterOption}) {
    var list = _doseHistory.where((d) => d.medicineId == medicineId).toList();

    if (filterOption == 'Today') {
      final now = DateTime.now();
      list = list.where((d) =>
          d.scheduledDate.year == now.year &&
          d.scheduledDate.month == now.month &&
          d.scheduledDate.day == now.day).toList();
    } else if (filterOption == 'Last 7 Days') {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      list = list.where((d) => d.scheduledDate.isAfter(cutoff)).toList();
    } else if (filterOption == 'Last 30 Days') {
      final cutoff = DateTime.now().subtract(const Duration(days: 30));
      list = list.where((d) => d.scheduledDate.isAfter(cutoff)).toList();
    } else if (range != null) {
      final start = DateTime(range.start.year, range.start.month, range.start.day);
      final end = DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59);
      list = list.where((d) =>
          (d.scheduledDate.isAfter(start) || d.scheduledDate.isAtSameMomentAs(start)) &&
          (d.scheduledDate.isBefore(end) || d.scheduledDate.isAtSameMomentAs(end))).toList();
    }

    list.sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
    return list;
  }

  Map<String, double> getWeeklyAdherenceData(String medicineId) {
    // Mock realistic weekly compliance rate
    if (medicineId == 'med_1') {
      return {'Mon': 1.0, 'Tue': 1.0, 'Wed': 0.5, 'Thu': 1.0, 'Fri': 1.0, 'Sat': 0.8, 'Sun': 1.0};
    } else if (medicineId == 'med_2') {
      return {'Mon': 1.0, 'Tue': 0.67, 'Wed': 1.0, 'Thu': 0.33, 'Fri': 1.0, 'Sat': 1.0, 'Sun': 0.67};
    } else if (medicineId == 'med_3') {
      return {'Mon': 1.0, 'Tue': 1.0, 'Wed': 1.0, 'Thu': 1.0, 'Fri': 1.0, 'Sat': 0.0, 'Sun': 1.0};
    }
    return {'Mon': 1.0, 'Tue': 1.0, 'Wed': 0.5, 'Thu': 1.0, 'Fri': 0.75, 'Sat': 1.0, 'Sun': 0.9};
  }

  double calculateAdherence(String medicineId) {
    if (medicineId == 'med_1') return 0.88;
    if (medicineId == 'med_2') return 0.76;
    if (medicineId == 'med_3') return 0.95;
    return 0.82;
  }
}

// ignore_for_file: constant_identifier_names

import 'package:flutter/material.dart';

/// Supported measurement units for medication dosage.
enum DosageUnit {
  mg('mg'),
  mcg('mcg'),
  g('g'),
  ml('ml'),
  l('L'),
  tablet('tablet'),
  capsule('capsule'),
  drops('drops'),
  syrup('syrup'),
  puff('puff'),
  unit('units');

  final String label;
  const DosageUnit(this.label);

  static DosageUnit fromString(String? val) {
    if (val == null) return DosageUnit.mg;
    final clean = val.trim().toLowerCase().replaceAll(RegExp(r's$'), '');
    for (final u in DosageUnit.values) {
      if (u.name.toLowerCase() == clean ||
          u.label.toLowerCase() == clean ||
          u.label.toLowerCase().replaceAll(RegExp(r's$'), '') == clean) {
        return u;
      }
    }
    return DosageUnit.mg;
  }
}

/// Frequency of medication intake.
enum FrequencyType {
  daily('Daily'),
  alternate('Alternate days'),
  weekly('Weekly'),
  custom('Custom');

  final String label;
  const FrequencyType(this.label);

  // Alias for backward compatibility
  static const FrequencyType alternateDays = FrequencyType.alternate;

  static FrequencyType fromString(String? val) {
    if (val == null) return FrequencyType.daily;
    final clean = val.trim().toLowerCase().replaceAll(RegExp(r'[\s_]'), '');
    if (clean == 'alternatedays' || clean == 'alternate') {
      return FrequencyType.alternate;
    }
    if (clean == 'weekly') return FrequencyType.weekly;
    if (clean == 'custom') return FrequencyType.custom;
    return FrequencyType.daily;
  }
}

/// Meal relation/timing for dose consumption.
enum TimingType {
  before_food('Before food'),
  after_food('After food'),
  empty_stomach('Empty stomach'),
  with_food('With food');

  final String label;
  const TimingType(this.label);

  static TimingType fromString(String? val) {
    if (val == null) return TimingType.after_food;
    final clean = val.trim().toLowerCase().replaceAll(RegExp(r'[\s_]'), '');
    if (clean == 'beforefood') return TimingType.before_food;
    if (clean == 'afterfood') return TimingType.after_food;
    if (clean == 'emptystomach') return TimingType.empty_stomach;
    if (clean == 'withfood') return TimingType.with_food;
    return TimingType.after_food;
  }

  // Backwards compatibility aliases
  static TimingType get beforeFood => TimingType.before_food;
  static TimingType get afterFood => TimingType.after_food;
  static TimingType get emptyStomach => TimingType.empty_stomach;
  static TimingType get withFood => TimingType.with_food;
  static TimingType get noRelation => TimingType.after_food;
}

/// Status of an individual adherence log entry.
enum AdherenceStatus {
  taken('Taken'),
  missed('Missed'),
  snoozed('Snoozed'),
  skipped('Skipped');

  final String label;
  const AdherenceStatus(this.label);

  static AdherenceStatus fromString(String? val) {
    if (val == null) return AdherenceStatus.taken;
    final clean = val.trim().toLowerCase();
    for (final s in AdherenceStatus.values) {
      if (s.name.toLowerCase() == clean || s.label.toLowerCase() == clean) {
        return s;
      }
    }
    return AdherenceStatus.taken;
  }
}

/// Represents an individual adherence log record.
class AdherenceEntry {
  final String id;
  final DateTime doseTime;
  final AdherenceStatus status;
  final DateTime? takenAt;
  final String? notes;

  const AdherenceEntry({
    required this.id,
    required this.doseTime,
    this.status = AdherenceStatus.taken,
    this.takenAt,
    this.notes,
  });

  bool get isTaken => status == AdherenceStatus.taken;
  bool get isMissed => status == AdherenceStatus.missed;
  bool get isSnoozed => status == AdherenceStatus.snoozed;
  bool get isSkipped => status == AdherenceStatus.skipped;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doseTime': doseTime.toIso8601String(),
      'status': status.name,
      'takenAt': takenAt?.toIso8601String(),
      'notes': notes,
    };
  }

  factory AdherenceEntry.fromJson(Map<String, dynamic> json) {
    return AdherenceEntry(
      id: json['id'] as String? ?? '',
      doseTime: json['doseTime'] != null
          ? DateTime.parse(json['doseTime'] as String)
          : DateTime.now(),
      status: AdherenceStatus.fromString(json['status'] as String?),
      takenAt: json['takenAt'] != null
          ? DateTime.parse(json['takenAt'] as String)
          : null,
      notes: json['notes'] as String?,
    );
  }

  AdherenceEntry copyWith({
    String? id,
    DateTime? doseTime,
    AdherenceStatus? status,
    DateTime? takenAt,
    String? notes,
  }) {
    return AdherenceEntry(
      id: id ?? this.id,
      doseTime: doseTime ?? this.doseTime,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      notes: notes ?? this.notes,
    );
  }
}

/// Represents a medication schedule, dosage parameters, reminder configuration,
/// and adherence history in the Hippo application.
class MedicineModel {
  final String id;
  final String name;
  final String? disease;
  final double dosage;
  final DosageUnit unit;
  final FrequencyType frequency;
  final List<int> customDays; // 1 = Monday, 7 = Sunday
  final TimingType timing;
  final List<TimeOfDay> times;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  final bool reminderEnabled;
  final TimeOfDay reminderTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final List<AdherenceEntry> adherenceLog;

  const MedicineModel({
    required this.id,
    required this.name,
    this.disease,
    required this.dosage,
    this.unit = DosageUnit.mg,
    this.frequency = FrequencyType.daily,
    this.customDays = const [],
    this.timing = TimingType.after_food,
    this.times = const [TimeOfDay(hour: 8, minute: 0)],
    required this.startDate,
    this.endDate,
    this.notes,
    this.reminderEnabled = true,
    this.reminderTime = const TimeOfDay(hour: 8, minute: 0),
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.adherenceLog = const [],
  });

  // --- Display & Conversion Getters ---

  /// Formatted dosage number (e.g. 500 or 2.5)
  String get dosageString =>
      dosage % 1 == 0 ? dosage.toInt().toString() : dosage.toString();

  /// Unit string representation (e.g. "mg")
  String get unitString => unit.label;

  /// User-facing display title (e.g. "Amoxicillin 500mg")
  String getDisplayName() => '$name $dosageString$unitString';

  /// Backwards-compatible string for disease/condition
  String get diseaseString => disease ?? 'General Health';

  /// Custom interval helper for backward compatibility
  int? get customInterval => customDays.isNotEmpty ? customDays.first : null;

  /// Duration days helper if endDate is set
  int? get durationDays => endDate?.difference(startDate).inDays;

  /// Backwards-compatible weekDays string list (e.g. ["Mon", "Wed"])
  List<String> get weekDays {
    const daysMap = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun'
    };
    return customDays.map((d) => daysMap[d] ?? 'Mon').toList();
  }

  /// Backwards-compatible time slots (e.g. ["morning", "night"])
  List<String> get timeOfDay {
    if (times.isEmpty) return const ['morning'];
    return times.map((t) {
      if (t.hour < 12) return 'morning';
      if (t.hour < 17) return 'afternoon';
      if (t.hour < 21) return 'evening';
      return 'night';
    }).toList();
  }

  /// Formatted scheduled times list (e.g. "08:00 AM, 08:00 PM")
  String get formattedTimes {
    if (times.isEmpty) return '08:00 AM';
    return times.map((t) {
      final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
      final minute = t.minute.toString().padLeft(2, '0');
      final period = t.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    }).join(', ');
  }

  /// Calculates total expected doses if fixed duration, or -1 if ongoing.
  int getTotalDoses() {
    if (endDate == null) return -1;
    final totalDays = endDate!.difference(startDate).inDays;
    if (totalDays <= 0) return times.isEmpty ? 1 : times.length;

    int activeDays = totalDays;
    if (frequency == FrequencyType.alternate) {
      activeDays = (activeDays / 2).ceil();
    } else if (frequency == FrequencyType.weekly && customDays.isNotEmpty) {
      final totalWeeks = (activeDays / 7).ceil();
      activeDays = totalWeeks * customDays.length;
    }

    final timesPerDay = times.isEmpty ? 1 : times.length;
    return activeDays * timesPerDay;
  }

  /// Calculates remaining treatment days if endDate is present.
  int? getDaysRemaining([DateTime? currentDate]) {
    if (endDate == null) return null;
    final now = currentDate ?? DateTime.now();
    final remaining = endDate!.difference(now).inDays;
    return remaining < 0 ? 0 : remaining;
  }

  /// Calculates end date helper
  DateTime? calculateEndDate() => endDate;

  /// Adherence completion percentage (0.0 to 1.0)
  double getProgressPercent({int dosesTaken = 0}) {
    final total = getTotalDoses();
    if (total > 0) {
      return (dosesTaken / total).clamp(0.0, 1.0);
    }
    if (endDate != null) {
      final totalDays = endDate!.difference(startDate).inDays;
      if (totalDays <= 0) return 1.0;
      final elapsedDays = DateTime.now().difference(startDate).inDays;
      return (elapsedDays / totalDays).clamp(0.0, 1.0);
    }
    return 0.0;
  }

  /// Finds the next upcoming dose DateTime from now.
  DateTime? getNextDoseTime([DateTime? fromTime]) {
    if (!isActive) return null;
    final now = fromTime ?? DateTime.now();
    if (endDate != null && now.isAfter(endDate!)) return null;

    final sortedTimes = List<TimeOfDay>.from(times)
      ..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

    if (sortedTimes.isEmpty) {
      sortedTimes.add(const TimeOfDay(hour: 8, minute: 0));
    }

    for (int dayOffset = 0; dayOffset < 365; dayOffset++) {
      final candidateDate = now.add(Duration(days: dayOffset));
      if (endDate != null && candidateDate.isAfter(endDate!)) return null;

      bool matchesFrequency = false;
      if (frequency == FrequencyType.daily) {
        matchesFrequency = true;
      } else if (frequency == FrequencyType.alternate) {
        matchesFrequency = (candidateDate.difference(startDate).inDays % 2 == 0);
      } else if (frequency == FrequencyType.weekly) {
        matchesFrequency = customDays.isEmpty || customDays.contains(candidateDate.weekday);
      } else if (frequency == FrequencyType.custom) {
        matchesFrequency = (candidateDate.difference(startDate).inDays % 1 == 0);
      }

      if (matchesFrequency) {
        for (final t in sortedTimes) {
          final doseDateTime = DateTime(
            candidateDate.year,
            candidateDate.month,
            candidateDate.day,
            t.hour,
            t.minute,
          );
          if (doseDateTime.isAfter(now)) {
            return doseDateTime;
          }
        }
      }
    }
    return null;
  }

  // --- JSON Serialization & Deserialization ---

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'disease': disease,
      'dosage': dosage,
      'unit': unit.name,
      'frequency': frequency.name,
      'customDays': customDays,
      'timing': timing.name,
      'times': times.map((t) => '${t.hour}:${t.minute}').toList(),
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'notes': notes,
      'reminderEnabled': reminderEnabled,
      'reminderTime': '${reminderTime.hour}:${reminderTime.minute}',
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'adherenceLog': adherenceLog.map((e) => e.toJson()).toList(),
    };
  }

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    // Parse times list
    List<TimeOfDay> parsedTimes = [];
    if (json['times'] is List) {
      parsedTimes = (json['times'] as List).map((t) {
        if (t is String && t.contains(':')) {
          final parts = t.split(':');
          return TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 8,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }
        return const TimeOfDay(hour: 8, minute: 0);
      }).toList();
    }
    if (parsedTimes.isEmpty) {
      parsedTimes = const [TimeOfDay(hour: 8, minute: 0)];
    }

    // Parse reminder time
    TimeOfDay parsedReminder = const TimeOfDay(hour: 8, minute: 0);
    if (json['reminderTime'] is String && (json['reminderTime'] as String).contains(':')) {
      final parts = (json['reminderTime'] as String).split(':');
      parsedReminder = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 8,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }

    // Parse dosage as double
    double parsedDosage = 500.0;
    if (json['dosage'] is num) {
      parsedDosage = (json['dosage'] as num).toDouble();
    } else if (json['dosage'] is String) {
      parsedDosage = double.tryParse(json['dosage'] as String) ?? 500.0;
    }

    // Parse custom days
    List<int> parsedCustomDays = [];
    if (json['customDays'] is List) {
      parsedCustomDays = (json['customDays'] as List)
          .map((e) => (e as num).toInt())
          .toList();
    }

    return MedicineModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      disease: json['disease'] as String?,
      dosage: parsedDosage,
      unit: DosageUnit.fromString(json['unit'] as String?),
      frequency: FrequencyType.fromString(json['frequency'] as String?),
      customDays: parsedCustomDays,
      timing: TimingType.fromString(json['timing'] as String?),
      times: parsedTimes,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      notes: json['notes'] as String?,
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderTime: parsedReminder,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now()),
      isActive: json['isActive'] as bool? ?? true,
      adherenceLog: (json['adherenceLog'] as List<dynamic>?)
              ?.map((e) => AdherenceEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  // --- CopyWith ---

  MedicineModel copyWith({
    String? id,
    String? name,
    String? disease,
    double? dosage,
    DosageUnit? unit,
    FrequencyType? frequency,
    List<int>? customDays,
    TimingType? timing,
    List<TimeOfDay>? times,
    DateTime? startDate,
    DateTime? endDate,
    String? notes,
    bool? reminderEnabled,
    TimeOfDay? reminderTime,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    List<AdherenceEntry>? adherenceLog,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      name: name ?? this.name,
      disease: disease ?? this.disease,
      dosage: dosage ?? this.dosage,
      unit: unit ?? this.unit,
      frequency: frequency ?? this.frequency,
      customDays: customDays ?? this.customDays,
      timing: timing ?? this.timing,
      times: times ?? this.times,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      adherenceLog: adherenceLog ?? this.adherenceLog,
    );
  }

  // --- Validation ---

  bool get isNameValid => name.trim().isNotEmpty;
  bool get isDosageValid => dosage > 0;
  bool get isTimesValid => times.isNotEmpty;
  bool get isValid => isNameValid && isDosageValid && isTimesValid;

  List<String> validate() {
    final errors = <String>[];
    if (!isNameValid) errors.add('Medicine name is required.');
    if (!isDosageValid) errors.add('Dosage amount must be greater than 0.');
    if (!isTimesValid) errors.add('At least one dose time must be specified.');
    return errors;
  }

  @override
  String toString() {
    return 'MedicineModel(id: $id, name: $name, dosage: $dosageString$unitString, frequency: ${frequency.name}, isActive: $isActive)';
  }
}

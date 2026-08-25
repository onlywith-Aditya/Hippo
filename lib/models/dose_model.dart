enum DoseStatus { pending, taken, missed, snoozed }

/// Represents an individual medication dose instance in the Hippo app.
class DoseModel {
  final String id;
  final String medicineId;
  final String medicineName;
  final String dosage;
  final String unit;
  final DateTime scheduledDate;
  final DateTime scheduledTime;
  final String timeOfDay;
  final String timing;
  final DoseStatus status;
  final DateTime? takenAt;
  final String? skipReason;
  final DateTime? snoozedUntil;

  const DoseModel({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.unit,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.timeOfDay,
    required this.timing,
    this.status = DoseStatus.pending,
    this.takenAt,
    this.skipReason,
    this.snoozedUntil,
  });

  /// Status checker methods
  bool isPending() => status == DoseStatus.pending;
  bool isTaken() => status == DoseStatus.taken;
  bool isMissed() => status == DoseStatus.missed;
  bool isSnoozed() => status == DoseStatus.snoozed;

  /// Marks dose as taken with optional timestamp (defaults to current time).
  DoseModel markTaken([DateTime? takenTime]) {
    return copyWith(
      status: DoseStatus.taken,
      takenAt: takenTime ?? DateTime.now(),
      snoozedUntil: null,
    );
  }

  /// Marks dose as missed with optional reason.
  DoseModel markMissed([String? reason]) {
    return copyWith(
      status: DoseStatus.missed,
      skipReason: reason,
      snoozedUntil: null,
    );
  }

  /// Snoozes the dose for a specified duration in minutes (defaults to 15 minutes).
  DoseModel snooze([int minutes = 15]) {
    final now = DateTime.now();
    return copyWith(
      status: DoseStatus.snoozed,
      snoozedUntil: now.add(Duration(minutes: minutes)),
    );
  }

  /// Converts this instance into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'dosage': dosage,
      'unit': unit,
      'scheduledDate': scheduledDate.toIso8601String(),
      'scheduledTime': scheduledTime.toIso8601String(),
      'timeOfDay': timeOfDay,
      'timing': timing,
      'status': status.name,
      'takenAt': takenAt?.toIso8601String(),
      'skipReason': skipReason,
      'snoozedUntil': snoozedUntil?.toIso8601String(),
    };
  }

  /// Creates a DoseModel from a JSON map.
  factory DoseModel.fromJson(Map<String, dynamic> json) {
    return DoseModel(
      id: json['id'] as String? ?? '',
      medicineId: json['medicineId'] as String? ?? '',
      medicineName: json['medicineName'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      scheduledDate: json['scheduledDate'] != null
          ? DateTime.parse(json['scheduledDate'] as String)
          : DateTime.now(),
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.parse(json['scheduledTime'] as String)
          : DateTime.now(),
      timeOfDay: json['timeOfDay'] as String? ?? '',
      timing: json['timing'] as String? ?? '',
      status: DoseStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DoseStatus.pending,
      ),
      takenAt: json['takenAt'] != null
          ? DateTime.parse(json['takenAt'] as String)
          : null,
      skipReason: json['skipReason'] as String?,
      snoozedUntil: json['snoozedUntil'] != null
          ? DateTime.parse(json['snoozedUntil'] as String)
          : null,
    );
  }

  /// Creates a copy with updated field values.
  DoseModel copyWith({
    String? id,
    String? medicineId,
    String? medicineName,
    String? dosage,
    String? unit,
    DateTime? scheduledDate,
    DateTime? scheduledTime,
    String? timeOfDay,
    String? timing,
    DoseStatus? status,
    DateTime? takenAt,
    String? skipReason,
    DateTime? snoozedUntil,
  }) {
    return DoseModel(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      unit: unit ?? this.unit,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      timing: timing ?? this.timing,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      skipReason: skipReason ?? this.skipReason,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
    );
  }

  @override
  String toString() {
    return 'DoseModel(id: $id, medicineName: $medicineName, status: ${status.name}, scheduledTime: $scheduledTime)';
  }
}

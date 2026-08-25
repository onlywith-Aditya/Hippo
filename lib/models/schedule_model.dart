import 'dose_model.dart';

/// Represents a grouped schedule for a specific date and time of day in the Hippo app.
class ScheduleModel {
  final String id;
  final DateTime date;
  final String timeOfDay; // morning / afternoon / night / bedtime
  final List<DoseModel> medicines;

  const ScheduleModel({
    required this.id,
    required this.date,
    required this.timeOfDay,
    required this.medicines,
  });

  /// Total number of doses in this schedule slot.
  int getTotalDoses() => medicines.length;

  /// Count of doses marked as taken.
  int getTakenDoses() => medicines.where((d) => d.isTaken()).length;

  /// Count of doses currently pending or snoozed.
  int getPendingDoses() =>
      medicines.where((d) => d.isPending() || d.isSnoozed()).length;

  /// Count of doses marked as missed.
  int getMissedDoses() => medicines.where((d) => d.isMissed()).length;

  /// Returns true if all doses in this schedule slot are taken.
  bool isComplete() =>
      medicines.isNotEmpty && medicines.every((d) => d.isTaken());

  /// Returns a new ScheduleModel with medicines sorted by scheduledTime.
  ScheduleModel sortByTime() {
    final sortedList = List<DoseModel>.from(medicines)
      ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    return copyWith(medicines: sortedList);
  }

  /// Converts this instance into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'timeOfDay': timeOfDay,
      'medicines': medicines.map((m) => m.toJson()).toList(),
    };
  }

  /// Deserializes a ScheduleModel from a JSON map.
  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String? ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : DateTime.now(),
      timeOfDay: json['timeOfDay'] as String? ?? '',
      medicines: (json['medicines'] as List<dynamic>?)
              ?.map((e) => DoseModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  /// Creates a copy with updated field values.
  ScheduleModel copyWith({
    String? id,
    DateTime? date,
    String? timeOfDay,
    List<DoseModel>? medicines,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      date: date ?? this.date,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      medicines: medicines ?? this.medicines,
    );
  }

  @override
  String toString() {
    return 'ScheduleModel(id: $id, timeOfDay: $timeOfDay, date: $date, totalDoses: ${getTotalDoses()})';
  }
}

class GymLog {
  final int? id;
  final int programDayId;
  final String date;
  final List<GymLogEntry> entries;

  const GymLog({
    this.id,
    required this.programDayId,
    required this.date,
    this.entries = const [],
  });

  factory GymLog.fromMap(Map<String, dynamic> map, [List<GymLogEntry>? entries]) {
    return GymLog(
      id: map['id'] as int?,
      programDayId: map['program_day_id'] as int,
      date: map['date'] as String,
      entries: entries ?? const [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'program_day_id': programDayId,
      'date': date,
    };
  }
}

class GymLogEntry {
  final int? id;
  final int gymLogId;
  final String exerciseName;
  final int setNumber;
  final int reps;
  final double weightKg;

  const GymLogEntry({
    this.id,
    required this.gymLogId,
    required this.exerciseName,
    required this.setNumber,
    required this.reps,
    required this.weightKg,
  });

  factory GymLogEntry.fromMap(Map<String, dynamic> map) {
    return GymLogEntry(
      id: map['id'] as int?,
      gymLogId: map['gym_log_id'] as int,
      exerciseName: map['exercise_name'] as String,
      setNumber: map['set_number'] as int,
      reps: map['reps'] as int,
      weightKg: (map['weight_kg'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'gym_log_id': gymLogId,
      'exercise_name': exerciseName,
      'set_number': setNumber,
      'reps': reps,
      'weight_kg': weightKg,
    };
  }
}

class Program {
  final int? id;
  final String name;
  final int isActive;
  final String createdAt;

  const Program({
    this.id,
    required this.name,
    this.isActive = 0,
    required this.createdAt,
  });

  factory Program.fromMap(Map<String, dynamic> map) {
    return Program(
      id: map['id'] as int?,
      name: map['name'] as String,
      isActive: map['is_active'] as int,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'is_active': isActive,
      'created_at': createdAt,
    };
  }
}

class ProgramDay {
  final int? id;
  final int programId;
  final String dayName;
  final String label;
  final int sortOrder;
  final String? cardioNote;

  const ProgramDay({
    this.id,
    required this.programId,
    required this.dayName,
    required this.label,
    required this.sortOrder,
    this.cardioNote,
  });

  factory ProgramDay.fromMap(Map<String, dynamic> map) {
    return ProgramDay(
      id: map['id'] as int?,
      programId: map['program_id'] as int,
      dayName: map['day_name'] as String,
      label: map['label'] as String,
      sortOrder: map['sort_order'] as int,
      cardioNote: map['cardio_note'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'program_id': programId,
      'day_name': dayName,
      'label': label,
      'sort_order': sortOrder,
      'cardio_note': cardioNote,
    };
  }
}

class ProgramExercise {
  final int? id;
  final int programDayId;
  final String exerciseName;
  final int targetSets;
  final String targetReps;
  final int restSeconds;
  final int sortOrder;

  const ProgramExercise({
    this.id,
    required this.programDayId,
    required this.exerciseName,
    required this.targetSets,
    required this.targetReps,
    this.restSeconds = 60,
    required this.sortOrder,
  });

  factory ProgramExercise.fromMap(Map<String, dynamic> map) {
    return ProgramExercise(
      id: map['id'] as int?,
      programDayId: map['program_day_id'] as int,
      exerciseName: map['exercise_name'] as String,
      targetSets: map['target_sets'] as int,
      targetReps: map['target_reps'] as String,
      restSeconds: map['rest_seconds'] as int,
      sortOrder: map['sort_order'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'program_day_id': programDayId,
      'exercise_name': exerciseName,
      'target_sets': targetSets,
      'target_reps': targetReps,
      'rest_seconds': restSeconds,
      'sort_order': sortOrder,
    };
  }
}

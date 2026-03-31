class RunningLog {
  final int? id;
  final String date;
  final double distanceKm;
  final int durationMinutes;
  final int calories;

  const RunningLog({
    this.id,
    required this.date,
    required this.distanceKm,
    required this.durationMinutes,
    required this.calories,
  });

  factory RunningLog.fromMap(Map<String, dynamic> map) {
    return RunningLog(
      id: map['id'] as int?,
      date: map['date'] as String,
      distanceKm: (map['distance_km'] as num).toDouble(),
      durationMinutes: map['duration_minutes'] as int,
      calories: map['calories'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date': date,
      'distance_km': distanceKm,
      'duration_minutes': durationMinutes,
      'calories': calories,
    };
  }
}

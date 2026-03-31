import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import '../database/gym_log_dao.dart';
import '../database/running_log_dao.dart';
import '../database/database_helper.dart';
import '../database/program_dao.dart';

class CsvExporter {
  final DatabaseHelper _dbHelper;

  CsvExporter(this._dbHelper);

  Future<void> exportAndShare() async {
    final gymLogDao = GymLogDao(_dbHelper);
    final runLogDao = RunningLogDao(_dbHelper);
    final programDao = ProgramDao(_dbHelper);

    final gymLogs = await gymLogDao.getAllLogs();
    final runLogs = await runLogDao.getAll();

    // Build a lookup for program day labels
    final programs = await programDao.getAllPrograms();
    final dayLabels = <int, String>{};
    for (final program in programs) {
      final days = await programDao.getDaysForProgram(program.id!);
      for (final day in days) {
        dayLabels[day.id!] = day.label;
      }
    }

    final rows = <List<dynamic>>[];

    // Header
    rows.add([
      'date',
      'type',
      'day_label',
      'exercise_name',
      'set_number',
      'reps',
      'weight_kg',
      'distance_km',
      'duration_minutes',
      'calories',
    ]);

    // Gym rows
    for (final log in gymLogs) {
      final dayLabel = dayLabels[log.programDayId] ?? '';
      if (log.entries.isEmpty) {
        rows.add([log.date, 'gym', dayLabel, '', '', '', '', '', '', '']);
      } else {
        for (final entry in log.entries) {
          rows.add([
            log.date,
            'gym',
            dayLabel,
            entry.exerciseName,
            entry.setNumber,
            entry.reps,
            entry.weightKg,
            '',
            '',
            '',
          ]);
        }
      }
    }

    // Running rows
    for (final log in runLogs) {
      rows.add([
        log.date,
        'running',
        '',
        '',
        '',
        '',
        '',
        log.distanceKm,
        log.durationMinutes,
        log.calories,
      ]);
    }

    // Sort by date ascending (skip header)
    if (rows.length > 1) {
      final header = rows[0];
      final data = rows.sublist(1);
      data.sort((a, b) => (a[0] as String).compareTo(b[0] as String));
      rows
        ..clear()
        ..add(header)
        ..addAll(data);
    }

    final csvString = const ListToCsvConverter().convert(rows);

    // Write to temp file
    final dir = Directory.systemTemp;
    final file = File(p.join(dir.path, 'gym_tracker_export.csv'));
    await file.writeAsString(csvString);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'GymTracker Data Export',
    );
  }
}

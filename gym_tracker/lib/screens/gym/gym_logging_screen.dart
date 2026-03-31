import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/program_provider.dart';
import '../../providers/gym_log_provider.dart';
import '../../models/program.dart';
import '../../models/gym_log.dart';

class GymLoggingScreen extends StatefulWidget {
  final ProgramDay programDay;

  const GymLoggingScreen({super.key, required this.programDay});

  @override
  State<GymLoggingScreen> createState() => _GymLoggingScreenState();
}

class _GymLoggingScreenState extends State<GymLoggingScreen> {
  late DateTime _selectedDate;
  List<ProgramExercise> _exercises = [];
  List<GymLog> _lastSessions = [];
  bool _lastSessionsExpanded = true;

  // exercise name -> list of {reps, weight} controllers per set
  final Map<String, List<_SetControllers>> _setInputs = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadData();
  }

  Future<void> _loadData() async {
    final programProvider = context.read<ProgramProvider>();
    final gymLogProvider = context.read<GymLogProvider>();

    await programProvider.loadExercisesForDay(widget.programDay.id!);
    _exercises = programProvider.exercises;

    await gymLogProvider.loadLastSessionsForDay(widget.programDay.id!, count: 2);
    _lastSessions = gymLogProvider.lastSessions;

    _initSetInputs();
    if (mounted) setState(() {});
  }

  void _initSetInputs() {
    _setInputs.clear();
    for (final exercise in _exercises) {
      final sets = <_SetControllers>[];
      for (var i = 0; i < exercise.targetSets; i++) {
        sets.add(_SetControllers());
      }
      _setInputs[exercise.exerciseName] = sets;
    }
  }

  @override
  void dispose() {
    for (final sets in _setInputs.values) {
      for (final s in sets) {
        s.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.programDay.label),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateSelector(),
            const SizedBox(height: 16),
            _buildLastSessionsPanel(),
            const SizedBox(height: 16),
            ..._exercises.map(_buildExerciseSection),
            if (widget.programDay.cardioNote != null &&
                widget.programDay.cardioNote!.isNotEmpty) ...[
              const Divider(),
              Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_run),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cardio: ${widget.programDay.cardioNote}',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Save Workout'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 1)),
        );
        if (picked != null) {
          setState(() => _selectedDate = picked);
        }
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.calendar_today),
              const SizedBox(width: 12),
              Text(
                DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              const Icon(Icons.edit, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLastSessionsPanel() {
    if (_lastSessions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: ExpansionTile(
        initiallyExpanded: _lastSessionsExpanded,
        onExpansionChanged: (v) => _lastSessionsExpanded = v,
        title: const Text('Last Sessions'),
        subtitle: Text('${_lastSessions.length} previous session(s)'),
        children: _lastSessions.map((session) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.date,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                ...(_groupEntriesByExercise(session.entries)).entries.map((e) {
                  final exerciseName = e.key;
                  final sets = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 4),
                    child: Text(
                      '$exerciseName: ${sets.map((s) => '${s.reps}×${s.weightKg}kg').join(', ')}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }),
                const Divider(),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Map<String, List<GymLogEntry>> _groupEntriesByExercise(List<GymLogEntry> entries) {
    final map = <String, List<GymLogEntry>>{};
    for (final entry in entries) {
      map.putIfAbsent(entry.exerciseName, () => []).add(entry);
    }
    return map;
  }

  Widget _buildExerciseSection(ProgramExercise exercise) {
    final sets = _setInputs[exercise.exerciseName] ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise.exerciseName,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              '${exercise.targetSets} sets × ${exercise.targetReps} reps, ${exercise.restSeconds}s rest',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            // Header row
            const Row(
              children: [
                SizedBox(width: 40, child: Text('Set', style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(child: Text('Reps', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 8),
                Expanded(child: Text('Weight (kg)', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
            const SizedBox(height: 4),
            ...List.generate(sets.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    SizedBox(width: 40, child: Text('${i + 1}')),
                    Expanded(
                      child: TextField(
                        controller: sets[i].repsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          border: OutlineInputBorder(),
                          hintText: 'Reps',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: sets[i].weightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          border: OutlineInputBorder(),
                          hintText: 'kg',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  sets.add(_SetControllers());
                });
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Set'),
            ),
          ],
        ),
      ),
    );
  }

  void _save() async {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final gymLogProvider = context.read<GymLogProvider>();

    // Check if log exists for this day+date
    final exists = await gymLogProvider.logExistsForDayAndDate(
      widget.programDay.id!,
      dateStr,
    );

    if (exists && mounted) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Overwrite?'),
          content: Text(
            'A log already exists for ${widget.programDay.dayName} on $dateStr. Overwrite?',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Overwrite')),
          ],
        ),
      );
      if (confirm != true) return;
    }

    // Build entries
    final entries = <GymLogEntry>[];
    for (final exercise in _exercises) {
      final sets = _setInputs[exercise.exerciseName] ?? [];
      for (var i = 0; i < sets.length; i++) {
        final repsText = sets[i].repsController.text.trim();
        final weightText = sets[i].weightController.text.trim();
        if (repsText.isEmpty && weightText.isEmpty) continue;

        final reps = int.tryParse(repsText) ?? 0;
        final weight = double.tryParse(weightText) ?? 0.0;

        entries.add(GymLogEntry(
          gymLogId: 0,
          exerciseName: exercise.exerciseName,
          setNumber: i + 1,
          reps: reps,
          weightKg: weight,
        ));
      }
    }

    if (entries.isEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No sets to save. Fill in at least one set.')),
      );
      return;
    }

    final log = GymLog(
      programDayId: widget.programDay.id!,
      date: dateStr,
    );

    final id = await gymLogProvider.saveLog(log, entries);
    if (mounted) {
      if (id > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Workout saved!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: ${gymLogProvider.error}')),
        );
      }
    }
  }
}

class _SetControllers {
  final TextEditingController repsController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  void dispose() {
    repsController.dispose();
    weightController.dispose();
  }
}

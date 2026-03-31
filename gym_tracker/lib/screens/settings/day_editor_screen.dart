import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/program_provider.dart';
import '../../models/program.dart';

class DayEditorScreen extends StatefulWidget {
  final int dayId;
  final int programId;

  const DayEditorScreen({super.key, required this.dayId, required this.programId});

  @override
  State<DayEditorScreen> createState() => _DayEditorScreenState();
}

class _DayEditorScreenState extends State<DayEditorScreen> {
  final _dayNameController = TextEditingController();
  final _labelController = TextEditingController();
  final _cardioNoteController = TextEditingController();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<ProgramProvider>();
    await provider.loadDaysForProgram(widget.programId);
    await provider.loadExercisesForDay(widget.dayId);

    final day = provider.days.where((d) => d.id == widget.dayId).firstOrNull;
    if (day != null && !_loaded) {
      _dayNameController.text = day.dayName;
      _labelController.text = day.label;
      _cardioNoteController.text = day.cardioNote ?? '';
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _dayNameController.dispose();
    _labelController.dispose();
    _cardioNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProgramProvider>();
    final exercises = provider.exercises;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Day'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveDay),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addExercise(context),
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _dayNameController,
              decoration: const InputDecoration(
                labelText: 'Day Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Label',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cardioNoteController,
              decoration: const InputDecoration(
                labelText: 'Cardio Note',
                hintText: 'e.g., Elliptical 20 min moderate',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            const Divider(),
            Row(
              children: [
                Text('Exercises', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text('${exercises.length} exercises', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            if (exercises.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No exercises yet. Tap + to add one.'),
                ),
              )
            else
              ...exercises.map((exercise) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(exercise.exerciseName),
                  subtitle: Text(
                    '${exercise.targetSets} sets × ${exercise.targetReps} reps, ${exercise.restSeconds}s rest',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteExercise(exercise.id!),
                  ),
                  onTap: () => _editExercise(exercise),
                ),
              )),
          ],
        ),
      ),
    );
  }

  void _saveDay() async {
    final dayName = _dayNameController.text.trim();
    final label = _labelController.text.trim();
    if (dayName.isEmpty || label.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Day name and label are required')),
      );
      return;
    }

    final provider = context.read<ProgramProvider>();
    final day = provider.days.where((d) => d.id == widget.dayId).firstOrNull;
    if (day != null) {
      await provider.updateDay(ProgramDay(
        id: day.id,
        programId: day.programId,
        dayName: dayName,
        label: label,
        sortOrder: day.sortOrder,
        cardioNote: _cardioNoteController.text.trim().isEmpty
            ? null
            : _cardioNoteController.text.trim(),
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Day saved')),
        );
      }
    }
  }

  void _addExercise(BuildContext context) async {
    final provider = context.read<ProgramProvider>();
    final result = await _showExerciseDialog();
    if (result != null && mounted) {
      await provider.createExercise(ProgramExercise(
        programDayId: widget.dayId,
        exerciseName: result['name']!,
        targetSets: int.parse(result['sets']!),
        targetReps: result['reps']!,
        restSeconds: int.parse(result['rest']!),
        sortOrder: provider.exercises.length,
      ));
    }
  }

  void _editExercise(ProgramExercise exercise) async {
    final result = await _showExerciseDialog(
      initialName: exercise.exerciseName,
      initialSets: exercise.targetSets.toString(),
      initialReps: exercise.targetReps,
      initialRest: exercise.restSeconds.toString(),
    );
    if (result != null && mounted) {
      final provider = context.read<ProgramProvider>();
      await provider.updateExercise(ProgramExercise(
        id: exercise.id,
        programDayId: exercise.programDayId,
        exerciseName: result['name']!,
        targetSets: int.parse(result['sets']!),
        targetReps: result['reps']!,
        restSeconds: int.parse(result['rest']!),
        sortOrder: exercise.sortOrder,
      ));
    }
  }

  Future<Map<String, String>?> _showExerciseDialog({
    String? initialName,
    String? initialSets,
    String? initialReps,
    String? initialRest,
  }) {
    final nameController = TextEditingController(text: initialName ?? '');
    final setsController = TextEditingController(text: initialSets ?? '4');
    final repsController = TextEditingController(text: initialReps ?? '10-12');
    final restController = TextEditingController(text: initialRest ?? '60');

    return showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(initialName == null ? 'Add Exercise' : 'Edit Exercise'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Exercise Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: setsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Target Sets'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: repsController,
                decoration: const InputDecoration(
                  labelText: 'Target Reps',
                  hintText: 'e.g., 10-12',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: restController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Rest (seconds)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final name = nameController.text.trim();
              final sets = setsController.text.trim();
              final reps = repsController.text.trim();
              final rest = restController.text.trim();
              if (name.isEmpty || sets.isEmpty || reps.isEmpty) return;
              Navigator.pop(ctx, {
                'name': name,
                'sets': sets,
                'reps': reps,
                'rest': rest.isEmpty ? '60' : rest,
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteExercise(int exerciseId) {
    context.read<ProgramProvider>().deleteExercise(exerciseId, widget.dayId);
  }
}

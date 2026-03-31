import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/program_provider.dart';
import '../../models/program.dart';
import 'day_editor_screen.dart';

class ProgramEditorScreen extends StatefulWidget {
  final int programId;

  const ProgramEditorScreen({super.key, required this.programId});

  @override
  State<ProgramEditorScreen> createState() => _ProgramEditorScreenState();
}

class _ProgramEditorScreenState extends State<ProgramEditorScreen> {
  final _nameController = TextEditingController();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<ProgramProvider>();
    await provider.loadDaysForProgram(widget.programId);

    final programs = provider.programs;
    final program = programs.where((p) => p.id == widget.programId).firstOrNull;
    if (program != null && !_loaded) {
      _nameController.text = program.name;
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProgramProvider>();
    final days = provider.days;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Program'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProgramName,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addDay(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Program Name',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('Days', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text('${days.length} days', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: days.isEmpty
                ? const Center(child: Text('No days yet. Tap + to add one.'))
                : ReorderableListView.builder(
                    itemCount: days.length,
                    onReorder: (oldIndex, newIndex) => _reorderDays(oldIndex, newIndex, days),
                    itemBuilder: (context, index) {
                      final day = days[index];
                      return Card(
                        key: ValueKey(day.id),
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: const Icon(Icons.drag_handle),
                          title: Text(day.dayName),
                          subtitle: Text(day.label),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deleteDay(day.id!, widget.programId),
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DayEditorScreen(
                                  dayId: day.id!,
                                  programId: widget.programId,
                                ),
                              ),
                            );
                            if (context.mounted) {
                              context.read<ProgramProvider>().loadDaysForProgram(widget.programId);
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _saveProgramName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Program name cannot be empty')),
      );
      return;
    }
    final provider = context.read<ProgramProvider>();
    final program = provider.programs.where((p) => p.id == widget.programId).firstOrNull;
    if (program != null) {
      await provider.updateProgram(Program(
        id: program.id,
        name: name,
        isActive: program.isActive,
        createdAt: program.createdAt,
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Program name saved')),
        );
      }
    }
  }

  void _addDay(BuildContext context) async {
    final provider = context.read<ProgramProvider>();
    final dayNameController = TextEditingController();
    final labelController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Day'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dayNameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Day Name',
                hintText: 'e.g., Saturday',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: labelController,
              decoration: const InputDecoration(
                labelText: 'Label',
                hintText: 'e.g., Chest + Front Shoulder',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );

    if (result == true) {
      final dayName = dayNameController.text.trim();
      final label = labelController.text.trim();
      if (dayName.isNotEmpty && label.isNotEmpty) {
        await provider.createDay(ProgramDay(
          programId: widget.programId,
          dayName: dayName,
          label: label,
          sortOrder: provider.days.length,
        ));
      }
    }
  }

  void _reorderDays(int oldIndex, int newIndex, List<ProgramDay> days) async {
    if (newIndex > oldIndex) newIndex--;
    final provider = context.read<ProgramProvider>();
    final movedDay = days[oldIndex];

    final reorderedDays = List<ProgramDay>.from(days);
    reorderedDays.removeAt(oldIndex);
    reorderedDays.insert(newIndex, movedDay);

    for (var i = 0; i < reorderedDays.length; i++) {
      final day = reorderedDays[i];
      await provider.updateDay(ProgramDay(
        id: day.id,
        programId: day.programId,
        dayName: day.dayName,
        label: day.label,
        sortOrder: i,
        cardioNote: day.cardioNote,
      ));
    }
    if (mounted) {
      provider.loadDaysForProgram(widget.programId);
    }
  }

  void _deleteDay(int dayId, int programId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Day'),
        content: const Text('Delete this day and all its exercises?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<ProgramProvider>().deleteDay(dayId, programId);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

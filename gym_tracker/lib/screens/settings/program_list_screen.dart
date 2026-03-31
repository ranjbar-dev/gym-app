import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/program_provider.dart';
import '../../models/program.dart';
import 'program_editor_screen.dart';

class ProgramListScreen extends StatefulWidget {
  const ProgramListScreen({super.key});

  @override
  State<ProgramListScreen> createState() => _ProgramListScreenState();
}

class _ProgramListScreenState extends State<ProgramListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProgramProvider>().loadPrograms();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProgramProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Programs')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createProgram(context),
        child: const Icon(Icons.add),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.programs.isEmpty
              ? const Center(child: Text('No programs yet. Tap + to create one.'))
              : ListView.builder(
                  itemCount: provider.programs.length,
                  itemBuilder: (context, index) {
                    final program = provider.programs[index];
                    final isActive = program.isActive == 1;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      color: isActive
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: ListTile(
                        title: Text(
                          program.name,
                          style: TextStyle(
                            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: isActive ? const Text('Active') : null,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) => _onMenuAction(value, program),
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'edit', child: Text('Edit')),
                            if (!isActive)
                              const PopupMenuItem(value: 'activate', child: Text('Set as Active')),
                            if (!isActive)
                              const PopupMenuItem(value: 'delete', child: Text('Delete')),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProgramEditorScreen(programId: program.id!),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _onMenuAction(String action, Program program) {
    final provider = context.read<ProgramProvider>();
    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProgramEditorScreen(programId: program.id!),
          ),
        );
      case 'activate':
        provider.setActiveProgram(program.id!);
      case 'delete':
        _confirmDelete(program);
    }
  }

  void _confirmDelete(Program program) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Program'),
        content: Text('Delete "${program.name}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<ProgramProvider>().deleteProgram(program.id!);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _createProgram(BuildContext context) async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Program'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Program Name',
            hintText: 'e.g., 6-Day Fat Loss',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, nameController.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty && context.mounted) {
      final provider = context.read<ProgramProvider>();
      final id = await provider.createProgram(Program(
        name: name,
        createdAt: DateTime.now().toIso8601String(),
      ));
      if (id > 0 && context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProgramEditorScreen(programId: id)),
        );
      }
    }
  }
}

import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../utils/csv_exporter.dart';
import 'program_list_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.fitness_center),
            title: const Text('Manage Programs'),
            subtitle: const Text('Create and edit workout programs'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProgramListScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.file_download),
            title: const Text('Export All Data'),
            subtitle: const Text('Export as CSV via share sheet'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _exportData(context),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('GymTracker'),
            subtitle: Text('Version 1.0.0 — Offline fitness tracking'),
          ),
        ],
      ),
    );
  }

  void _exportData(BuildContext context) async {
    try {
      final exporter = CsvExporter(DatabaseHelper.instance);
      await exporter.exportAndShare();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }
}


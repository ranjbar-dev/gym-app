import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/running_log_provider.dart';
import '../../models/running_log.dart';

class RunningScreen extends StatefulWidget {
  const RunningScreen({super.key});

  @override
  State<RunningScreen> createState() => _RunningScreenState();
}

class _RunningScreenState extends State<RunningScreen> {
  final _distanceController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    context.read<RunningLogProvider>().loadRecentLogs();
  }

  @override
  void dispose() {
    _distanceController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RunningLogProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Running')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateSelector(),
            const SizedBox(height: 16),
            TextField(
              controller: _distanceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Distance (km)',
                border: OutlineInputBorder(),
                hintText: 'e.g., 5.2',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
                border: OutlineInputBorder(),
                hintText: 'e.g., 32',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calories',
                border: OutlineInputBorder(),
                hintText: 'e.g., 350',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Save Run'),
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            Text('Recent Runs', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (provider.recentLogs.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No running sessions yet.'),
                ),
              )
            else
              ...provider.recentLogs.map((log) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.directions_run),
                  title: Text(log.date),
                  subtitle: Text(
                    '${log.distanceKm} km • ${log.durationMinutes} min • ${log.calories} cal',
                  ),
                ),
              )),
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

  void _save() async {
    final distanceText = _distanceController.text.trim();
    final durationText = _durationController.text.trim();
    final caloriesText = _caloriesController.text.trim();

    if (distanceText.isEmpty || durationText.isEmpty || caloriesText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final distance = double.tryParse(distanceText);
    final duration = int.tryParse(durationText);
    final calories = int.tryParse(caloriesText);

    if (distance == null || distance <= 0 ||
        duration == null || duration <= 0 ||
        calories == null || calories <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid positive numbers')),
      );
      return;
    }

    final provider = context.read<RunningLogProvider>();
    final log = RunningLog(
      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      distanceKm: distance,
      durationMinutes: duration,
      calories: calories,
    );

    final id = await provider.addLog(log);
    if (mounted) {
      if (id > 0) {
        _distanceController.clear();
        _durationController.clear();
        _caloriesController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Run saved!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${provider.error}')),
        );
      }
    }
  }
}


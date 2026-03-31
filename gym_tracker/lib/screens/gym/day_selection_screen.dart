import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/program_provider.dart';
import '../../providers/gym_log_provider.dart';
import 'gym_logging_screen.dart';

class DaySelectionScreen extends StatefulWidget {
  const DaySelectionScreen({super.key});

  @override
  State<DaySelectionScreen> createState() => _DaySelectionScreenState();
}

class _DaySelectionScreenState extends State<DaySelectionScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final programProvider = context.read<ProgramProvider>();
    await programProvider.loadPrograms();

    if (programProvider.activeProgram != null) {
      await programProvider.loadDaysForProgram(programProvider.activeProgram!.id!);
      if (mounted) {
        await context.read<GymLogProvider>().loadAllLogs();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final programProvider = context.watch<ProgramProvider>();
    final gymLogProvider = context.watch<GymLogProvider>();
    final activeProgram = programProvider.activeProgram;
    final days = programProvider.days;
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Gym')),
      body: activeProgram == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.fitness_center, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'No active program',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('Go to Settings to create and activate a program.'),
                  ],
                ),
              ),
            )
          : programProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : days.isEmpty
                  ? const Center(child: Text('No days in this program. Edit it in Settings.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: days.length,
                      itemBuilder: (context, index) {
                        final day = days[index];
                        final loggedToday = gymLogProvider.allLogs.any(
                          (log) => log.programDayId == day.id && log.date == todayStr,
                        );

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Icon(
                              loggedToday ? Icons.check_circle : Icons.circle_outlined,
                              color: loggedToday ? Colors.green : Colors.grey,
                              size: 32,
                            ),
                            title: Text(
                              day.dayName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(day.label),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GymLoggingScreen(
                                    programDay: day,
                                  ),
                                ),
                              );
                              if (mounted) _loadData();
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}


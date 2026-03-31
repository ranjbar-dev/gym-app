import 'package:flutter/material.dart';
import '../../models/gym_log.dart';
import '../../models/running_log.dart';

class HistoryDetailScreen extends StatelessWidget {
  final dynamic item; // _HistoryItem from history_list_screen

  const HistoryDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    if (item.gymLog != null) {
      return _buildGymDetail(context, item.gymLog as GymLog);
    } else if (item.runningLog != null) {
      return _buildRunningDetail(context, item.runningLog as RunningLog);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Detail')),
      body: const Center(child: Text('No data')),
    );
  }

  Widget _buildGymDetail(BuildContext context, GymLog log) {
    final grouped = <String, List<GymLogEntry>>{};
    for (final entry in log.entries) {
      grouped.putIfAbsent(entry.exerciseName, () => []).add(entry);
    }

    return Scaffold(
      appBar: AppBar(title: Text('Gym — ${log.date}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Date: ${log.date}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          ...grouped.entries.map((e) {
            final exerciseName = e.key;
            final sets = e.value;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exerciseName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    ...sets.map((s) => Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 4),
                      child: Text('Set ${s.setNumber}: ${s.reps} reps × ${s.weightKg} kg'),
                    )),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRunningDetail(BuildContext context, RunningLog log) {
    return Scaffold(
      appBar: AppBar(title: Text('Run — ${log.date}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow('Date', log.date),
                    const Divider(),
                    _detailRow('Distance', '${log.distanceKm} km'),
                    const Divider(),
                    _detailRow('Duration', '${log.durationMinutes} minutes'),
                    const Divider(),
                    _detailRow('Calories', '${log.calories} cal'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

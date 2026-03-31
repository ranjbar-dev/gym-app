import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/gym_log_provider.dart';
import '../../providers/running_log_provider.dart';
import '../../providers/program_provider.dart';
import '../../models/gym_log.dart';
import '../../models/running_log.dart';
import 'history_detail_screen.dart';

enum _HistoryFilter { all, gym, running }

class HistoryListScreen extends StatefulWidget {
  const HistoryListScreen({super.key});

  @override
  State<HistoryListScreen> createState() => _HistoryListScreenState();
}

class _HistoryListScreenState extends State<HistoryListScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final gymProvider = context.read<GymLogProvider>();
    final runProvider = context.read<RunningLogProvider>();
    await gymProvider.loadAllLogs();
    await runProvider.loadAllLogs();
  }

  @override
  Widget build(BuildContext context) {
    final gymProvider = context.watch<GymLogProvider>();
    final runProvider = context.watch<RunningLogProvider>();
    final programProvider = context.watch<ProgramProvider>();

    final items = _buildItems(gymProvider.allLogs, runProvider.allLogs, programProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No sessions logged yet.'))
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) => _buildItem(context, items[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          SegmentedButton<_HistoryFilter>(
            segments: const [
              ButtonSegment(value: _HistoryFilter.all, label: Text('All')),
              ButtonSegment(value: _HistoryFilter.gym, label: Text('Gym')),
              ButtonSegment(value: _HistoryFilter.running, label: Text('Run')),
            ],
            selected: {_filter},
            onSelectionChanged: (s) => setState(() => _filter = s.first),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              Icons.date_range,
              color: (_startDate != null || _endDate != null) ? Theme.of(context).colorScheme.primary : null,
            ),
            onPressed: _pickDateRange,
          ),
          if (_startDate != null || _endDate != null)
            IconButton(
              icon: const Icon(Icons.clear, size: 18),
              onPressed: () => setState(() {
                _startDate = null;
                _endDate = null;
              }),
            ),
        ],
      ),
    );
  }

  void _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (range != null) {
      setState(() {
        _startDate = range.start;
        _endDate = range.end;
      });
    }
  }

  List<_HistoryItem> _buildItems(
    List<GymLog> gymLogs,
    List<RunningLog> runLogs,
    ProgramProvider programProvider,
  ) {
    final items = <_HistoryItem>[];

    if (_filter != _HistoryFilter.running) {
      for (final log in gymLogs) {
        final day = programProvider.days.where((d) => d.id == log.programDayId).firstOrNull;
        items.add(_HistoryItem(
          date: log.date,
          type: 'gym',
          label: day?.label ?? 'Unknown Day',
          detail: '${log.entries.length} exercises logged',
          gymLog: log,
        ));
      }
    }

    if (_filter != _HistoryFilter.gym) {
      for (final log in runLogs) {
        items.add(_HistoryItem(
          date: log.date,
          type: 'running',
          label: '${log.distanceKm} km • ${log.durationMinutes} min',
          detail: '${log.calories} cal',
          runningLog: log,
        ));
      }
    }

    // Filter by date range
    if (_startDate != null || _endDate != null) {
      items.removeWhere((item) {
        final date = DateTime.tryParse(item.date);
        if (date == null) return false;
        if (_startDate != null && date.isBefore(_startDate!)) return true;
        if (_endDate != null && date.isAfter(_endDate!.add(const Duration(days: 1)))) return true;
        return false;
      });
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Widget _buildItem(BuildContext context, _HistoryItem item) {
    final isGym = item.type == 'gym';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(
          isGym ? Icons.fitness_center : Icons.directions_run,
          color: isGym ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.tertiary,
        ),
        title: Text(item.label),
        subtitle: Text('${item.date} • ${item.detail}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HistoryDetailScreen(item: item),
            ),
          );
        },
      ),
    );
  }
}

class _HistoryItem {
  final String date;
  final String type;
  final String label;
  final String detail;
  final GymLog? gymLog;
  final RunningLog? runningLog;

  _HistoryItem({
    required this.date,
    required this.type,
    required this.label,
    required this.detail,
    this.gymLog,
    this.runningLog,
  });
}


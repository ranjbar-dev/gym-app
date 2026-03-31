import 'package:flutter/material.dart';

enum HistoryFilterType { all, gym, running }

class FilterBar extends StatelessWidget {
  final HistoryFilterType selected;
  final ValueChanged<HistoryFilterType> onFilterChanged;
  final VoidCallback onDateRangeTap;
  final bool hasDateRange;
  final VoidCallback? onClearDateRange;

  const FilterBar({
    super.key,
    required this.selected,
    required this.onFilterChanged,
    required this.onDateRangeTap,
    this.hasDateRange = false,
    this.onClearDateRange,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          SegmentedButton<HistoryFilterType>(
            segments: const [
              ButtonSegment(value: HistoryFilterType.all, label: Text('All')),
              ButtonSegment(value: HistoryFilterType.gym, label: Text('Gym')),
              ButtonSegment(value: HistoryFilterType.running, label: Text('Run')),
            ],
            selected: {selected},
            onSelectionChanged: (s) => onFilterChanged(s.first),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              Icons.date_range,
              color: hasDateRange ? Theme.of(context).colorScheme.primary : null,
            ),
            onPressed: onDateRangeTap,
          ),
          if (hasDateRange && onClearDateRange != null)
            IconButton(
              icon: const Icon(Icons.clear, size: 18),
              onPressed: onClearDateRange,
            ),
        ],
      ),
    );
  }
}

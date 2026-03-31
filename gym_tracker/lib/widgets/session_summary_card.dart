import 'package:flutter/material.dart';

class SessionSummaryCard extends StatelessWidget {
  final String date;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  const SessionSummaryCard({
    super.key,
    required this.date,
    required this.title,
    required this.subtitle,
    this.icon = Icons.fitness_center,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text('$date • $subtitle'),
        trailing: onTap != null ? const Icon(Icons.chevron_right) : null,
        onTap: onTap,
      ),
    );
  }
}

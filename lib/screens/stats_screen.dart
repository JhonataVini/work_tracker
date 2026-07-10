import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

/// Version 2 — This week / this month totals + overtime.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final now = DateTime.now();

    final week = app.hoursForWeekOf(now);
    final month = app.hoursForMonthOf(now);
    final overtime = app.overtimeForWeekOf(now);
    final threshold = app.settings.weeklyOvertimeThreshold;

    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatCard(
            icon: Icons.view_week,
            title: 'This week',
            value: '${week.toStringAsFixed(1)} h',
            subtitle: 'Threshold: ${threshold.toStringAsFixed(0)} h/week',
            color: Theme.of(context).colorScheme.primary,
          ),
          _StatCard(
            icon: Icons.calendar_month,
            title: 'This month',
            value: '${month.toStringAsFixed(1)} h',
            color: Theme.of(context).colorScheme.tertiary,
          ),
          _StatCard(
            icon: Icons.trending_up,
            title: 'Overtime (this week)',
            value: '${overtime.toStringAsFixed(1)} h',
            subtitle: overtime > 0
                ? 'Above your weekly threshold'
                : 'No overtime yet',
            color: overtime > 0
                ? Colors.orange
                : Theme.of(context).colorScheme.outline,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final Color color;
  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(value,
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: color)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        style: TextStyle(
                            fontSize: 12, color: Theme.of(context).hintColor)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

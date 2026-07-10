import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/shift.dart';
import '../state/app_state.dart';
import 'add_edit_shift_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  Future<void> _openEditor(BuildContext context, {Shift? existing}) async {
    final result = await Navigator.push<Shift>(
      context,
      MaterialPageRoute(builder: (_) => AddEditShiftScreen(shift: existing)),
    );
    if (result != null && context.mounted) {
      await context.read<AppState>().addOrUpdate(result);
    }
  }

  Future<void> _delete(BuildContext context, Shift shift) async {
    final app = context.read<AppState>();
    await app.delete(shift.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Shift deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => app.addOrUpdate(shift),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    if (app.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final results = app.search(_query);

    return Scaffold(
      appBar: AppBar(title: const Text('My Shifts'), centerTitle: false),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add shift'),
      ),
      body: Column(
        children: [
          // V2 search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchBar(
              hintText: 'Search by note or date (e.g. 2024-05)',
              leading: const Icon(Icons.search),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          _SummaryCard(count: app.shifts.length, totalHours: app.totalHours),
          Expanded(
            child: results.isEmpty
                ? _EmptyState(hasQuery: _query.isNotEmpty)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final s = results[i];
                      return _ShiftTile(
                        shift: s,
                        onEdit: () => _openEditor(context, existing: s),
                        onDelete: () => _delete(context, s),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int count;
  final double totalHours;
  const _SummaryCard({required this.count, required this.totalHours});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Metric(label: 'Days worked', value: '$count'),
          Container(
              width: 1,
              height: 40,
              color: cs.onPrimaryContainer.withOpacity(0.15)),
          _Metric(label: 'Total hours', value: totalHours.toStringAsFixed(1)),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: cs.onPrimaryContainer)),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 13,
                color: cs.onPrimaryContainer.withOpacity(0.8))),
      ],
    );
  }
}

class _ShiftTile extends StatelessWidget {
  final Shift shift;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _ShiftTile({
    required this.shift,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateLabel = DateFormat('EEE, d MMM yyyy').format(shift.date);
    final timeLabel =
        '${shift.start.format(context)} – ${shift.end.format(context)}'
        '${shift.breakMinutes > 0 ? '  ·  ${shift.breakMinutes}m break' : ''}';

    return Dismissible(
      key: ValueKey(shift.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete, color: cs.onErrorContainer),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onTap: onEdit,
          leading: CircleAvatar(
            backgroundColor: cs.primary.withOpacity(0.15),
            child: Icon(Icons.work_outline, color: cs.primary),
          ),
          title: Text(dateLabel,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(shift.note.isEmpty
                ? timeLabel
                : '$timeLabel\n${shift.note}'),
          ),
          isThreeLine: shift.note.isNotEmpty,
          trailing: Text(shift.durationLabel,
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasQuery;
  const _EmptyState({required this.hasQuery});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(hasQuery ? Icons.search_off : Icons.event_busy,
              size: 72, color: Colors.grey),
          const SizedBox(height: 16),
          Text(hasQuery ? 'No matches' : 'No shifts yet',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(hasQuery
              ? 'Try a different search term.'
              : 'Tap “Add shift” to log your first work day.'),
        ],
      ),
    );
  }
}

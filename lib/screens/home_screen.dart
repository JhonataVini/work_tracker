import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/shift.dart';
import '../services/shift_storage.dart';
import 'add_edit_shift_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = ShiftStorage();
  List<Shift> _shifts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final shifts = await _storage.loadShifts();
    setState(() {
      _shifts = shifts;
      _loading = false;
    });
  }

  Future<void> _persist() async => _storage.saveShifts(_shifts);

  double get _totalHours =>
      _shifts.fold(0.0, (sum, s) => sum + s.workedHours);

  Future<void> _openEditor({Shift? existing}) async {
    final result = await Navigator.push<Shift>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditShiftScreen(shift: existing),
      ),
    );
    if (result == null) return;

    setState(() {
      final idx = _shifts.indexWhere((s) => s.id == result.id);
      if (idx >= 0) {
        _shifts[idx] = result; // edit
      } else {
        _shifts.add(result); // add
      }
      _shifts.sort((a, b) => b.date.compareTo(a.date));
    });
    await _persist();
  }

  Future<void> _delete(Shift shift) async {
    setState(() => _shifts.removeWhere((s) => s.id == shift.id));
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Shift deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            setState(() {
              _shifts.add(shift);
              _shifts.sort((a, b) => b.date.compareTo(a.date));
            });
            await _persist();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Shifts'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add shift'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _SummaryCard(
                  count: _shifts.length,
                  totalHours: _totalHours,
                ),
                Expanded(
                  child: _shifts.isEmpty
                      ? _EmptyState(onAdd: () => _openEditor())
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                          itemCount: _shifts.length,
                          itemBuilder: (context, i) {
                            final s = _shifts[i];
                            return _ShiftTile(
                              shift: s,
                              onEdit: () => _openEditor(existing: s),
                              onDelete: () => _delete(s),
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
                fontSize: 13, color: cs.onPrimaryContainer.withOpacity(0.8))),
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
        '${shift.start.format(context)} – ${shift.end.format(context)}';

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
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.event_busy, size: 72, color: Colors.grey),
          SizedBox(height: 16),
          Text('No shifts yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text('Tap “Add shift” to log your first work day.'),
        ],
      ),
    );
  }
}

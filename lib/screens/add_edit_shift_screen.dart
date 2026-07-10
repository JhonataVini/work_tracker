import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/shift.dart';

/// Screen used for BOTH adding a new shift and editing an existing one.
/// Pass `shift` to edit; leave null to add.
class AddEditShiftScreen extends StatefulWidget {
  final Shift? shift;
  const AddEditShiftScreen({super.key, this.shift});

  @override
  State<AddEditShiftScreen> createState() => _AddEditShiftScreenState();
}

class _AddEditShiftScreenState extends State<AddEditShiftScreen> {
  late DateTime _date;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late int _breakMinutes;
  late TextEditingController _noteCtrl;

  bool get _isEditing => widget.shift != null;

  @override
  void initState() {
    super.initState();
    final s = widget.shift;
    _date = s?.date ?? DateTime.now();
    _start = s?.start ?? const TimeOfDay(hour: 9, minute: 0);
    _end = s?.end ?? const TimeOfDay(hour: 17, minute: 0);
    _breakMinutes = s?.breakMinutes ?? 0;
    _noteCtrl = TextEditingController(text: s?.note ?? '');
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _start = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  void _setBreak(int minutes) {
    setState(() => _breakMinutes = minutes.clamp(0, 12 * 60));
  }

  void _save() {
    final result = (widget.shift ??
            Shift(
              id: const Uuid().v4(),
              date: _date,
              start: _start,
              end: _end,
            ))
        .copyWith(
      date: _date,
      start: _start,
      end: _end,
      breakMinutes: _breakMinutes,
      note: _noteCtrl.text.trim(),
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    // live duration preview
    final preview = Shift(
        id: 'x', date: _date, start: _start, end: _end, breakMinutes: _breakMinutes);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit shift' : 'Add shift'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Field(
            icon: Icons.calendar_today,
            label: 'Date',
            value: DateFormat('EEE, d MMM yyyy').format(_date),
            onTap: _pickDate,
          ),
          _Field(
            icon: Icons.login,
            label: 'Start time',
            value: _start.format(context),
            onTap: () => _pickTime(isStart: true),
          ),
          _Field(
            icon: Icons.logout,
            label: 'Finish time',
            value: _end.format(context),
            onTap: () => _pickTime(isStart: false),
          ),
          // ---- Unpaid break ----
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  const Icon(Icons.free_breakfast_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Unpaid break'),
                        Text('$_breakMinutes min',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => _setBreak(_breakMinutes - 5),
                    icon: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filledTonal(
                    onPressed: () => _setBreak(_breakMinutes + 5),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ),
          // Quick presets
          Wrap(
            spacing: 8,
            children: [0, 15, 30, 45, 60].map((m) {
              return ChoiceChip(
                label: Text(m == 0 ? 'No break' : '$m min'),
                selected: _breakMinutes == m,
                onSelected: (_) => _setBreak(m),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [ 
                Row(
              children: [
                const Icon(Icons.timelapse),
                const SizedBox(width: 12),
                Text('Paid time: ${preview.durationLabel}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
               ],
                ),
                if (_breakMinutes > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Gross ${preview.grossMinutes ~/ 60}h ${preview.grossMinutes % 60}m − $_breakMinutes min unpaid break',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.notes),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: Text(_isEditing ? 'Save changes' : 'Add shift'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  const _Field({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

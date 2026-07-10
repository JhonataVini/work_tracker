import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/shift.dart';
import '../state/app_state.dart';
import 'add_edit_shift_screen.dart';

/// Version 2 — Calendar view with day markers + shifts for the selected day.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final cs = Theme.of(context).colorScheme;
    final dayShifts = app.shiftsOn(_selectedDay);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: TableCalendar<Shift>(
              firstDay: DateTime(2020),
              lastDay: DateTime(2100),
              focusedDay: _focusedDay,
              selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
              eventLoader: app.shiftsOn, // dots on days with shifts
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarStyle: CalendarStyle(
                markerDecoration:
                    BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                todayDecoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.3),
                    shape: BoxShape.circle),
                selectedDecoration:
                    BoxDecoration(color: cs.primary, shape: BoxShape.circle),
              ),
              headerStyle: const HeaderStyle(
                  formatButtonVisible: false, titleCentered: true),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(DateFormat('EEE, d MMM yyyy').format(_selectedDay),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('${dayShifts.length} shift(s)'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: dayShifts.isEmpty
                ? const Center(child: Text('No shifts on this day'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: dayShifts.map((s) {
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: ListTile(
                          leading: Icon(Icons.work_outline, color: cs.primary),
                          title: Text(
                              '${s.start.format(context)} – ${s.end.format(context)}'
                              '${s.breakMinutes > 0 ? '  ·  ${s.breakMinutes}m break' : ''}'),
                          subtitle: s.note.isEmpty ? null : Text(s.note),
                          trailing: Text(s.durationLabel,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary)),
                          onTap: () async {
                            final result = await Navigator.push<Shift>(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      AddEditShiftScreen(shift: s)),
                            );
                            if (result != null && context.mounted) {
                              await context
                                  .read<AppState>()
                                  .addOrUpdate(result);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

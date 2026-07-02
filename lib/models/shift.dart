import 'package:flutter/material.dart';

/// A single work shift for one day.
class Shift {
  final String id;
  final DateTime date;        // the day worked
  final TimeOfDay start;      // start time
  final TimeOfDay end;        // finish time
  final String note;

  Shift({
    required this.id,
    required this.date,
    required this.start,
    required this.end,
    this.note = '',
  });

  /// Duration worked in minutes (handles overnight shifts that cross midnight).
  int get workedMinutes {
    final startM = start.hour * 60 + start.minute;
    var endM = end.hour * 60 + end.minute;
    if (endM < startM) endM += 24 * 60; // crossed midnight
    return endM - startM;
  }

  double get workedHours => workedMinutes / 60.0;

  /// e.g. "8h 30m"
  String get durationLabel {
    final h = workedMinutes ~/ 60;
    final m = workedMinutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  // ---- JSON (for shared_preferences storage) ----

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'startH': start.hour,
        'startM': start.minute,
        'endH': end.hour,
        'endM': end.minute,
        'note': note,
      };

  factory Shift.fromJson(Map<String, dynamic> j) => Shift(
        id: j['id'] as String,
        date: DateTime.parse(j['date'] as String),
        start: TimeOfDay(hour: j['startH'] as int, minute: j['startM'] as int),
        end: TimeOfDay(hour: j['endH'] as int, minute: j['endM'] as int),
        note: (j['note'] as String?) ?? '',
      );

  Shift copyWith({
    DateTime? date,
    TimeOfDay? start,
    TimeOfDay? end,
    String? note,
  }) =>
      Shift(
        id: id,
        date: date ?? this.date,
        start: start ?? this.start,
        end: end ?? this.end,
        note: note ?? this.note,
      );
}
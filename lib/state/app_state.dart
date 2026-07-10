import 'package:flutter/material.dart';
import '../models/shift.dart';
import '../models/app_settings.dart';
import '../services/shift_storage.dart';
import '../services/settings_storage.dart';

/// Central app store shared by every screen via `provider`.
class AppState extends ChangeNotifier {
  final _shiftStorage = ShiftStorage();
  final _settingsStorage = SettingsStorage();

  List<Shift> _shifts = [];
  AppSettings _settings = AppSettings.defaults();
  bool loading = true;

  List<Shift> get shifts => List.unmodifiable(_shifts);
  AppSettings get settings => _settings;

  Future<void> init() async {
    _shifts = await _shiftStorage.loadShifts();
    _settings = await _settingsStorage.load();
    loading = false;
    notifyListeners();
  }

  // ---------- CRUD ----------
  Future<void> addOrUpdate(Shift shift) async {
    final idx = _shifts.indexWhere((s) => s.id == shift.id);
    if (idx >= 0) {
      _shifts[idx] = shift;
    } else {
      _shifts.add(shift);
    }
    _shifts.sort((a, b) => b.date.compareTo(a.date));
    await _shiftStorage.saveShifts(_shifts);
    notifyListeners();
  }

  Future<void> delete(String id) async {
    _shifts.removeWhere((s) => s.id == id);
    await _shiftStorage.saveShifts(_shifts);
    notifyListeners();
  }

  Future<void> restoreAll(List<Shift> shifts) async {
    _shifts = shifts..sort((a, b) => b.date.compareTo(a.date));
    await _shiftStorage.saveShifts(_shifts);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings s) async {
    _settings = s;
    await _settingsStorage.save(s);
    notifyListeners();
  }

  // ---------- V2 stats ----------
  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime startOfWeek(DateTime d) {
    final day = _dateOnly(d);
    return day.subtract(Duration(days: day.weekday - 1)); // Monday
  }

  double get totalHours =>
      _shifts.fold(0.0, (sum, s) => sum + s.workedHours);

  double hoursForWeekOf(DateTime ref) {
    final start = startOfWeek(ref);
    final end = start.add(const Duration(days: 7));
    return _shifts.where((s) {
      final d = _dateOnly(s.date);
      return !d.isBefore(start) && d.isBefore(end);
    }).fold(0.0, (sum, s) => sum + s.workedHours);
  }

  double hoursForMonthOf(DateTime ref) => _shifts
      .where((s) => s.date.year == ref.year && s.date.month == ref.month)
      .fold(0.0, (sum, s) => sum + s.workedHours);

  double overtimeForWeekOf(DateTime ref) {
    final h = hoursForWeekOf(ref);
    final t = _settings.weeklyOvertimeThreshold;
    return h > t ? h - t : 0;
  }

  List<Shift> shiftsOn(DateTime day) {
    final d = _dateOnly(day);
    return _shifts.where((s) => _dateOnly(s.date) == d).toList();
  }

  /// Search by note text or formatted date (used in home search bar).
  List<Shift> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return shifts;
    return _shifts.where((s) {
      final dateStr = s.date.toIso8601String().toLowerCase();
      return s.note.toLowerCase().contains(q) || dateStr.contains(q);
    }).toList();
  }
}

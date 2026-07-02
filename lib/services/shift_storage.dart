import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shift.dart';

/// Handles saving/loading shifts locally using shared_preferences.
/// (For larger datasets you could swap this for sqflite with the same API.)
class ShiftStorage {
  static const _key = 'shifts_v1';

  Future<List<Shift>> loadShifts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final List decoded = jsonDecode(raw) as List;
    final shifts = decoded
        .map((e) => Shift.fromJson(e as Map<String, dynamic>))
        .toList();
    // newest first
    shifts.sort((a, b) => b.date.compareTo(a.date));
    return shifts;
  }

  Future<void> saveShifts(List<Shift> shifts) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(shifts.map((s) => s.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
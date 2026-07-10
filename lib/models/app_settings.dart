import 'package:flutter/material.dart';

/// User preferences (persisted locally).
class AppSettings {
  final ThemeMode themeMode;              // system / light / dark
  final double weeklyOvertimeThreshold;   // hours after which overtime starts
  final bool notificationsEnabled;
  final int reminderHour;                 // daily reminder time
  final int reminderMinute;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.weeklyOvertimeThreshold = 40,
    this.notificationsEnabled = false,
    this.reminderHour = 18,
    this.reminderMinute = 0,
  });

  factory AppSettings.defaults() => const AppSettings();

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? weeklyOvertimeThreshold,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        weeklyOvertimeThreshold:
            weeklyOvertimeThreshold ?? this.weeklyOvertimeThreshold,
        notificationsEnabled:
            notificationsEnabled ?? this.notificationsEnabled,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'weeklyOvertimeThreshold': weeklyOvertimeThreshold,
        'notificationsEnabled': notificationsEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == j['themeMode'],
          orElse: () => ThemeMode.system,
        ),
        weeklyOvertimeThreshold:
            (j['weeklyOvertimeThreshold'] as num?)?.toDouble() ?? 40,
        notificationsEnabled: j['notificationsEnabled'] as bool? ?? false,
        reminderHour: j['reminderHour'] as int? ?? 18,
        reminderMinute: j['reminderMinute'] as int? ?? 0,
      );
}

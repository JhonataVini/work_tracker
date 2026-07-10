import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../state/app_state.dart';
import '../services/pdf_service.dart';
import '../services/notification_service.dart';
import '../services/cloud_backup.dart';

/// Version 2 (overtime threshold) + Version 3 (dark mode, notifications,
/// PDF export, cloud backup) live here.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Replace with the signed-in user's uid once you add Firebase Auth.
  static const _backupId = 'demo-user';

  void _snack(BuildContext c, String msg) => ScaffoldMessenger.of(c)
      .showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final settings = app.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ---------- V3: Dark mode ----------
          const _SectionHeader('Appearance'),
          RadioListTile<ThemeMode>(
            title: const Text('System default'),
            value: ThemeMode.system,
            groupValue: settings.themeMode,
            onChanged: (v) =>
                app.updateSettings(settings.copyWith(themeMode: v)),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Light'),
            value: ThemeMode.light,
            groupValue: settings.themeMode,
            onChanged: (v) =>
                app.updateSettings(settings.copyWith(themeMode: v)),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Dark'),
            value: ThemeMode.dark,
            groupValue: settings.themeMode,
            onChanged: (v) =>
                app.updateSettings(settings.copyWith(themeMode: v)),
          ),

          // ---------- V2: Overtime threshold ----------
          const _SectionHeader('Overtime'),
          ListTile(
            leading: const Icon(Icons.trending_up),
            title: const Text('Weekly overtime threshold'),
            subtitle: Text(
                '${settings.weeklyOvertimeThreshold.toStringAsFixed(0)} hours/week'),
          ),
          Slider(
            min: 20,
            max: 60,
            divisions: 40,
            label: '${settings.weeklyOvertimeThreshold.toStringAsFixed(0)} h',
            value: settings.weeklyOvertimeThreshold,
            onChanged: (v) => app.updateSettings(
                settings.copyWith(weeklyOvertimeThreshold: v)),
          ),

          // ---------- V3: Notifications ----------
          const _SectionHeader('Reminders'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active),
            title: const Text('Daily reminder'),
            subtitle: Text(settings.notificationsEnabled
                ? 'Every day at ${settings.reminderTime.format(context)}'
                : 'Off'),
            value: settings.notificationsEnabled,
            onChanged: (on) async {
              await app.updateSettings(
                  settings.copyWith(notificationsEnabled: on));
              if (on) {
                await NotificationService.scheduleDailyReminder(
                    settings.reminderTime);
                if (context.mounted) _snack(context, 'Daily reminder set');
              } else {
                await NotificationService.cancelDailyReminder();
              }
            },
          ),
          if (settings.notificationsEnabled)
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Reminder time'),
              trailing: Text(settings.reminderTime.format(context)),
              onTap: () async {
                final picked = await showTimePicker(
                    context: context, initialTime: settings.reminderTime);
                if (picked != null) {
                  await app.updateSettings(settings.copyWith(
                      reminderHour: picked.hour,
                      reminderMinute: picked.minute));
                  await NotificationService.scheduleDailyReminder(picked);
                }
              },
            ),

          // ---------- V3: Export & Backup ----------
          const _SectionHeader('Data'),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf),
            title: const Text('Export to PDF'),
            subtitle: const Text('Preview, print or share your shifts'),
            onTap: () async {
              if (app.shifts.isEmpty) {
                _snack(context, 'No shifts to export');
                return;
              }
              await PdfService.exportShifts(app.shifts);
            },
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload),
            title: const Text('Back up to cloud'),
            subtitle: const Text('Requires Firebase setup'),
            onTap: () async {
              try {
                await CloudBackup().backup(_backupId, app.shifts);
                if (context.mounted) _snack(context, 'Backup complete');
              } catch (e) {
                if (context.mounted) {
                  _snack(context, 'Backup failed: configure Firebase first');
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.cloud_download),
            title: const Text('Restore from cloud'),
            onTap: () async {
              try {
                final restored = await CloudBackup().restore(_backupId);
                await app.restoreAll(restored);
                if (context.mounted) {
                  _snack(context, 'Restored ${restored.length} shift(s)');
                }
              } catch (e) {
                if (context.mounted) {
                  _snack(context, 'Restore failed: configure Firebase first');
                }
              }
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shift.dart';

/// Version 3 — Cloud backup using Firebase Firestore.
///
/// Setup required (one time):
///  1. Create a Firebase project and run `flutterfire configure`.
///  2. Call `await Firebase.initializeApp()` in main() (see main.dart).
///  3. For real users, add Firebase Auth and use the user's uid as [backupId].
///     Here we use a device/user id you pass in.
///
/// Backup writes all shifts into a single document; restore reads them back.
class CloudBackup {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String backupId) =>
      _db.collection('backups').doc(backupId);

  Future<void> backup(String backupId, List<Shift> shifts) async {
    await _doc(backupId).set({
      'updatedAt': FieldValue.serverTimestamp(),
      'shifts': shifts.map((s) => s.toJson()).toList(),
    });
  }

  Future<List<Shift>> restore(String backupId) async {
    final snap = await _doc(backupId).get();
    final data = snap.data();
    if (data == null || data['shifts'] == null) return [];
    return (data['shifts'] as List)
        .map((e) => Shift.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

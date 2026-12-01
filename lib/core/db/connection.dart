import 'package:drift_flutter/drift_flutter.dart';
import 'package:task_flow/core/db/app_database.dart';

/// Opens the on-device database file.
///
/// `shareAcrossIsolates` lets the UI isolate and the notification-action
/// isolate talk to one drift server isolate (verified in ROADMAP 0.2.3,
/// DECISIONS §8).
AppDatabase openAppDatabase() => AppDatabase(
  driftDatabase(
    name: 'task_flow',
    native: const DriftNativeOptions(shareAcrossIsolates: true),
  ),
);

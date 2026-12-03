import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Where backups go to and come from (ROADMAP 1.11): the system save dialog,
/// file chooser and folder chooser. Tests use a fake.
abstract interface class BackupFiles {
  /// Asks the user where to save [bytes]; `false` when cancelled.
  Future<bool> save(String fileName, Uint8List bytes, {String? mimeType});

  /// Lets the user choose a backup zip; `null` when cancelled.
  Future<Uint8List?> pickBackup();

  /// Lets the user choose the backup folder; `null` when cancelled or when the
  /// system only offers a folder the app cannot write to (Android).
  Future<String?> pickDirectory();
}

/// The system dialogs (Storage Access Framework on Android: no storage
/// permission is needed).
class SystemBackupFiles implements BackupFiles {
  const new();

  @override
  Future<bool> save(
    String fileName,
    Uint8List bytes, {
    String? mimeType,
  }) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType ?? 'application/octet-stream',
    );
    return saved != null;
  }

  @override
  Future<Uint8List?> pickBackup() async {
    final picked = await FilePicker.pickFiles();
    if (picked.isEmpty) return null;
    return await picked.first.readAsBytes();
  }

  @override
  Future<String?> pickDirectory() async {
    final uri = await FilePicker.pickDirectory();
    // On Android the choice is a content:// tree the app cannot write with
    // plain file access; only a real folder (desktop) is usable here.
    return uri != null && uri.scheme == 'file' ? uri.toFilePath() : null;
  }
}

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// A file copied into the store: where it is and what it is.
class StoredFile {
  const new({
    required this.relPath,
    required this.sizeBytes,
    required this.sha256,
  });

  final String relPath;
  final int sizeBytes;
  final String sha256;
}

/// The attachment files on disk: `attachments/<id>.<ext>` below the
/// documents folder (DATA_MODEL §3). Knows nothing about the database.
class AttachmentStore {
  new(this._root);

  /// The documents folder (resolved lazily; tests pass a temp folder).
  final Future<Directory> Function() _root;

  static const folder = 'attachments';

  /// Copies [source] to `attachments/<id>.<extension>` and measures it.
  Future<StoredFile> put({
    required String id,
    required String extension,
    required File source,
  }) async {
    final root = await _root();
    final relPath = p.posix.join(
      folder,
      extension.isEmpty ? id : '$id.$extension',
    );
    final target = File(p.join(root.path, relPath));
    await target.parent.create(recursive: true);
    final copy = await source.copy(target.path);
    try {
      final digest = await sha256.bind(copy.openRead()).first;
      return StoredFile(
        relPath: relPath,
        sizeBytes: await copy.length(),
        sha256: digest.toString(),
      );
    } on Object {
      await _deleteQuietly(copy);
      rethrow;
    }
  }

  /// The file behind [relPath] (it may not exist).
  Future<File> file(String relPath) async =>
      File(p.join((await _root()).path, relPath));

  /// Deletes the file; a file that is already gone is fine.
  Future<void> remove(String relPath) async {
    await _deleteQuietly(await file(relPath));
  }

  Future<void> _deleteQuietly(File file) async {
    if (file.existsSync()) await file.delete();
  }
}

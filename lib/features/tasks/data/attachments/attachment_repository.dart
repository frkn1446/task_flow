import 'dart:io';

import 'package:drift/drift.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_store.dart';
import 'package:task_flow/features/tasks/data/attachments/file_kinds.dart';
import 'package:task_flow/features/tasks/data/attachments/image_shrinker.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';

/// The attachments of tasks, projects, routines and routine steps
/// (ROADMAP 1.3). Rows live in the database, bytes in [AttachmentStore].
///
/// Deleting is soft like everywhere else: the row gets `deleted_at` and the
/// file stays until [purge]. Attachments follow the visibility of their
/// owner; deleting or restoring a task never touches them.
class AttachmentRepository {
  new(
    this._db,
    this._clock,
    this._ids,
    this._deviceId,
    this._store,
    this._shrinker,
    this._logger,
    this._shrinkPhotos,
  );

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final Future<String> Function() _deviceId;
  final AttachmentStore _store;
  final ImageShrinker _shrinker;
  final AppLogger _logger;
  final bool Function() _shrinkPhotos;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  SimpleSelectStatement<$AttachmentsTable, AttachmentRow> _live(
    AttachmentOwnerType type,
    String ownerId,
  ) => _db.select(_db.attachments)
    ..where(
      (t) =>
          t.ownerType.equals(type.storageName) &
          t.ownerId.equals(ownerId) &
          t.deletedAt.isNull(),
    )
    ..orderBy([
      (t) => OrderingTerm.asc(t.sortKey),
      (t) => OrderingTerm.asc(t.id),
    ]);

  /// The live attachments of one owner in order.
  Stream<List<Attachment>> watchFor(AttachmentOwnerType type, String ownerId) =>
      _live(type, ownerId).watch().map(_toModels);

  Future<List<Attachment>> getFor(
    AttachmentOwnerType type,
    String ownerId,
  ) async => _toModels(await _live(type, ownerId).get());

  /// One live attachment; `null` when it does not exist or is in the trash.
  Stream<Attachment?> watch(String id) =>
      (_db.select(_db.attachments)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _toModel(row));

  /// One attachment, trashed or not; `null` when the id is unknown.
  Future<Attachment?> get(String id) async {
    final row = await (_db.select(
      _db.attachments,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  /// The attachments of one owner that are in the trash, newest first.
  Future<List<Attachment>> getDeletedFor(
    AttachmentOwnerType type,
    String ownerId,
  ) async => _toModels(
    await (_db.select(_db.attachments)
          ..where(
            (t) =>
                t.ownerType.equals(type.storageName) &
                t.ownerId.equals(ownerId) &
                t.deletedAt.isNotNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
        .get(),
  );

  /// Stores the file at [sourcePath] as an attachment of the owner.
  ///
  /// Photos are shrunk first when the setting asks for it; a shrink that
  /// fails is logged and the original is stored instead. The source file is
  /// left alone. No size limit (DECISIONS X7).
  Future<Attachment> add({
    required AttachmentOwnerType ownerType,
    required String ownerId,
    required String sourcePath,
    required String fileName,
  }) async {
    final name = fileName.trim().isEmpty ? 'file' : fileName.trim();
    final mime = mimeOf(name);
    final kind = kindOf(mime);
    final extension = extensionOf(name);
    var source = File(sourcePath);
    File? shrunk;
    if (kind == AttachmentKind.image && _shrinkPhotos()) {
      shrunk = await _tryShrink(sourcePath, extension);
      if (shrunk != null) source = shrunk;
    }
    final id = _ids.newId();
    StoredFile? stored;
    try {
      stored = await _store.put(id: id, extension: extension, source: source);
      final existing = await getFor(ownerType, ownerId);
      final now = _nowMs;
      await _db
          .into(_db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: id,
              createdAt: now,
              updatedAt: now,
              deviceId: await _deviceId(),
              ownerType: ownerType.storageName,
              ownerId: ownerId,
              kind: kind.storageName,
              fileName: name,
              mime: mime,
              sizeBytes: stored.sizeBytes,
              sha256: stored.sha256,
              relPath: stored.relPath,
              sortKey: keyBetween(
                existing.isEmpty ? null : existing.last.sortKey,
                null,
              ),
            ),
          );
    } on Object {
      // No row, so no file either.
      if (stored != null) await _store.remove(stored.relPath);
      rethrow;
    } finally {
      if (shrunk != null && shrunk.existsSync()) await shrunk.delete();
    }
    return (await get(id))!;
  }

  Future<File?> _tryShrink(String path, String extension) async {
    try {
      return await _shrinker.shrink(path, extension: extension);
    } on Object catch (error, stack) {
      _logger.warning(
        'attachments',
        'Shrinking $path failed; storing the original',
        error: error,
        stack: stack,
      );
      return null;
    }
  }

  /// Moves [id] to the trash. The file stays on disk.
  Future<void> delete(String id) =>
      _write(id, AttachmentsCompanion(deletedAt: Value(_nowMs)));

  /// Brings [id] back from the trash.
  Future<void> restore(String id) => _write(
    id,
    const AttachmentsCompanion(deletedAt: Value(null)),
    onlyLive: false,
  );

  /// Gives everything attached to one owner to another one (a task that
  /// became a routine, or back).
  Future<void> moveAll(
    (AttachmentOwnerType, String) from,
    (AttachmentOwnerType, String) to,
  ) async {
    for (final a in await getFor(from.$1, from.$2)) {
      await _write(
        a.id,
        AttachmentsCompanion(
          ownerType: Value(to.$1.storageName),
          ownerId: Value(to.$2),
        ),
      );
    }
  }

  /// Removes the row and the file for good (the trash purge, ROADMAP 1.9).
  Future<void> purge(String id) async {
    final row = await (_db.select(
      _db.attachments,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (_db.delete(_db.attachments)..where((t) => t.id.equals(id))).go();
    await _store.remove(row.relPath);
  }

  /// The file of [attachment] when it is on disk, else `null` (lost files
  /// show a placeholder with "yeniden ekle", DESIGN §7).
  Future<File?> fileOf(Attachment attachment) async {
    final file = await _store.file(attachment.relPath);
    return file.existsSync() ? file : null;
  }

  Future<void> _write(
    String id,
    AttachmentsCompanion changes, {
    bool onlyLive = true,
  }) async {
    final stamped = changes.copyWith(
      updatedAt: Value(_nowMs),
      deviceId: Value(await _deviceId()),
    );
    final changed =
        await (_db.update(_db.attachments)..where(
              (t) => onlyLive
                  ? t.id.equals(id) & t.deletedAt.isNull()
                  : t.id.equals(id),
            ))
            .write(stamped);
    if (changed == 0) throw StateError('Attachment $id does not exist');
  }

  List<Attachment> _toModels(List<AttachmentRow> rows) => [
    for (final row in rows) _toModel(row),
  ];

  Attachment _toModel(AttachmentRow row) => Attachment(
    id: row.id,
    ownerType: AttachmentOwnerType.fromStorage(row.ownerType),
    ownerId: row.ownerId,
    kind: AttachmentKind.fromStorage(row.kind),
    fileName: row.fileName,
    mime: row.mime,
    sizeBytes: row.sizeBytes,
    sha256: row.sha256,
    relPath: row.relPath,
    sortKey: row.sortKey,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
    deletedAt: row.deletedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row.deletedAt!, isUtc: true),
  );
}

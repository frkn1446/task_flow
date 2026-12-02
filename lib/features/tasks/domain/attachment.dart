import 'package:freezed_annotation/freezed_annotation.dart';

part 'attachment.freezed.dart';

/// What an attachment hangs on (`attachments.owner_type`).
enum AttachmentOwnerType {
  task('task'),
  project('project'),
  routine('routine'),
  routineStep('routine_step');

  new(this.storageName);

  final String storageName;

  static AttachmentOwnerType fromStorage(String value) => values.firstWhere(
    (type) => type.storageName == value,
    orElse: () => throw FormatException('Unknown attachment owner "$value"'),
  );
}

/// How an attachment is shown: photos get a thumbnail and a full-screen
/// viewer, everything else a file tile (`attachments.kind`).
enum AttachmentKind {
  image('image'),
  file('file');

  new(this.storageName);

  final String storageName;

  static AttachmentKind fromStorage(String value) => values.firstWhere(
    (kind) => kind.storageName == value,
    orElse: () => throw FormatException('Unknown attachment kind "$value"'),
  );
}

/// One attached file (DATA_MODEL §3).
@freezed
abstract class Attachment with _$Attachment {
  const factory({
    required String id,
    required AttachmentOwnerType ownerType,
    required String ownerId,
    required AttachmentKind kind,
    required String fileName,
    required String mime,
    required int sizeBytes,
    required String sha256,

    /// Path below the documents folder: `attachments/<id>.<ext>`.
    required String relPath,
    required String sortKey,
    required DateTime createdAt,

    /// Set while the attachment sits in the trash.
    DateTime? deletedAt,
  }) = _Attachment;
}

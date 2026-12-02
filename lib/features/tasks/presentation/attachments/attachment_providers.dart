import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_picker.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_repository.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_store.dart';
import 'package:task_flow/features/tasks/data/attachments/external_opener.dart';
import 'package:task_flow/features/tasks/data/attachments/image_shrinker.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';

part 'attachment_providers.g.dart';

/// The folder holding `attachments/`: the app documents folder. Tests
/// override this with a temporary folder.
@Riverpod(keepAlive: true)
Future<Directory> Function() attachmentsRoot(Ref ref) =>
    getApplicationDocumentsDirectory;

@Riverpod(keepAlive: true)
AttachmentStore attachmentStore(Ref ref) =>
    AttachmentStore(ref.watch(attachmentsRootProvider));

/// Camera, gallery and file chooser. Tests override it with a fake.
@Riverpod(keepAlive: true)
AttachmentPicker attachmentPicker(Ref ref) => SystemAttachmentPicker();

@Riverpod(keepAlive: true)
ImageShrinker imageShrinker(Ref ref) => const SystemImageShrinker();

/// Opens files and web addresses in other apps. Tests override it.
@Riverpod(keepAlive: true)
ExternalOpener externalOpener(Ref ref) => const SystemExternalOpener();

@Riverpod(keepAlive: true)
AttachmentRepository attachmentRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return AttachmentRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
    ref.watch(attachmentStoreProvider),
    ref.watch(imageShrinkerProvider),
    ref.watch(appLoggerProvider),
    () => ref.read(settingProvider(AppSettings.shrinkPhotos)),
  );
}

/// The live attachments of one owner.
@riverpod
Stream<List<Attachment>> attachmentsOf(
  Ref ref,
  AttachmentOwnerType type,
  String ownerId,
) => ref.watch(attachmentRepositoryProvider).watchFor(type, ownerId);

/// One live attachment (the viewer page).
@riverpod
Stream<Attachment?> attachmentById(Ref ref, String id) =>
    ref.watch(attachmentRepositoryProvider).watch(id);

/// The file of [attachment] on disk, `null` when it is gone.
@riverpod
Future<File?> attachmentFile(Ref ref, Attachment attachment) =>
    ref.watch(attachmentRepositoryProvider).fileOf(attachment);

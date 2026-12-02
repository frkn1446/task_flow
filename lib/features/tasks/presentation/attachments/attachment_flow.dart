import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Where a new attachment comes from.
enum AttachmentSource { camera, gallery, files }

/// Asks where the attachment comes from (unless [source] says), picks it and
/// stores it on the owner (ROADMAP 1.3.2). Failures are logged and reported
/// in a message; a cancelled picker does nothing. Returns the number of files
/// attached.
Future<int> addAttachmentsFlow(
  BuildContext context,
  WidgetRef ref, {
  required AttachmentOwnerType ownerType,
  required String ownerId,
  AttachmentSource? source,
}) async {
  final chosen = source ?? await _askSource(context);
  if (chosen == null) return 0;
  if (!context.mounted) return 0;
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final picker = ref.read(attachmentPickerProvider);
  final repo = ref.read(attachmentRepositoryProvider);
  final logger = ref.read(appLoggerProvider);
  try {
    final picked = switch (chosen) {
      AttachmentSource.camera => await picker.camera(),
      AttachmentSource.gallery => await picker.gallery(),
      AttachmentSource.files => await picker.files(),
    };
    for (final file in picked) {
      await repo.add(
        ownerType: ownerType,
        ownerId: ownerId,
        sourcePath: file.path,
        fileName: file.name,
      );
    }
    return picked.length;
  } on Object catch (error, stack) {
    logger.error(
      'attachments',
      'Attaching a file to ${ownerType.storageName} $ownerId failed',
      error: error,
      stackTrace: stack,
    );
    messenger?.showSnackBar(SnackBar(content: Text(l10n.attachmentAddFailed)));
    return 0;
  }
}

Future<AttachmentSource?> _askSource(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<AttachmentSource>(
    context,
    title: l10n.attachmentAdd,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetRow(
          label: l10n.attachmentCamera,
          onTap: () => Navigator.of(sheet).pop(AttachmentSource.camera),
        ),
        SheetRow(
          label: l10n.attachmentGallery,
          onTap: () => Navigator.of(sheet).pop(AttachmentSource.gallery),
        ),
        SheetRow(
          label: l10n.attachmentFile,
          onTap: () => Navigator.of(sheet).pop(AttachmentSource.files),
        ),
      ],
    ),
  );
}

import 'dart:io' show Platform;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/notifications/share_port.dart';
import 'package:task_flow/features/share/domain/shared_item.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'share_providers.g.dart';

@riverpod
SharePort sharePort(Ref ref) =>
    Platform.isAndroid ? const ChannelSharePort() : const NoopSharePort();

/// Takes what another app shared and makes an Inbox task of it (with the
/// picture attached); returns the title, or `null` when nothing was waiting
/// (ROADMAP 4.6.1).
@Riverpod(keepAlive: true)
Future<String?> shareImport(Ref ref) async {
  final item = SharedItem.fromMap(await ref.read(sharePortProvider).take());
  if (item == null) return null;
  final l10n = lookupAppLocalizations(appLocale);
  final data = sharedTask(item, imageTitle: l10n.shareImageTitle);
  final tasks = ref.read(taskRepositoryProvider);
  try {
    final task = await tasks.create(title: data.title, notes: data.notes);
    if (data.url != null) {
      await tasks.update(task.copyWith(url: data.url));
    }
    final image = item.imagePath;
    if (image != null) {
      await ref
          .read(attachmentRepositoryProvider)
          .add(
            ownerType: AttachmentOwnerType.task,
            ownerId: task.id,
            sourcePath: image,
            fileName: image.split(RegExp(r'[\/]')).last,
          );
    }
    return data.title;
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .error(
          'share',
          'Saving a shared item failed',
          error: error,
          stackTrace: stack,
        );
    return null;
  }
}

import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';

part 'run_providers.g.dart';

/// The first photo attached to a routine step, shown large while the step
/// runs; `null` when there is none (or its file is gone).
@riverpod
Future<File?> stepImage(Ref ref, String stepId) async {
  final repo = ref.watch(attachmentRepositoryProvider);
  final all = await repo.getFor(AttachmentOwnerType.routineStep, stepId);
  final image = all.where((a) => a.kind == AttachmentKind.image).firstOrNull;
  return image == null ? null : await repo.fileOf(image);
}

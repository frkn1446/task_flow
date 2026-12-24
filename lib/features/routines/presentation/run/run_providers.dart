import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';

part 'run_providers.g.dart';

/// How far today's (or last night's) run got, live from `ui_state`.
@riverpod
Stream<StepProgress> routineRunProgress(
  Ref ref,
  String routineId,
  LogicalDate day,
) => ref
    .watch(uiStateStoreProvider)
    .watch(routineRunKey(routineId, day))
    .map(StepProgress.parse);

/// The result of a routine on [day], live; `null` while it is open.
@riverpod
Stream<RoutineLog?> routineLogOn(Ref ref, String routineId, LogicalDate day) =>
    ref
        .watch(routineLogRepositoryProvider)
        .watchRange(day, day)
        .map((all) => all.where((l) => l.routineId == routineId).firstOrNull);

/// The first photo attached to a routine step, shown large while the step
/// runs; `null` when there is none (or its file is gone).
@riverpod
Future<File?> stepImage(Ref ref, String stepId) async {
  final repo = ref.watch(attachmentRepositoryProvider);
  final all = await repo.getFor(AttachmentOwnerType.routineStep, stepId);
  final image = all.where((a) => a.kind == AttachmentKind.image).firstOrNull;
  return image == null ? null : await repo.fileOf(image);
}

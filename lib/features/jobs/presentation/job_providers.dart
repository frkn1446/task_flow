import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/jobs/data/job_form_service.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

part 'job_providers.g.dart';

@Riverpod(keepAlive: true)
JobFormService jobFormService(Ref ref) => JobFormService(
  db: ref.watch(appDatabaseProvider),
  tasks: ref.watch(taskRepositoryProvider),
  checklist: ref.watch(checklistRepositoryProvider),
  routines: ref.watch(routineRepositoryProvider),
  reminders: ref.watch(reminderRepositoryProvider),
  attachments: ref.watch(attachmentRepositoryProvider),
  work: ref.watch(workServiceProvider),
);

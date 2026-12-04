import 'package:drift/drift.dart';
import 'package:task_flow/core/db/schema_versions.dart';
import 'package:task_flow/core/db/tables/app_meta.dart';
import 'package:task_flow/core/db/tables/attachments.dart';
import 'package:task_flow/core/db/tables/checklist_items.dart';
import 'package:task_flow/core/db/tables/day_plans.dart';
import 'package:task_flow/core/db/tables/gamification.dart';
import 'package:task_flow/core/db/tables/locked_days.dart';
import 'package:task_flow/core/db/tables/progress_logs.dart';
import 'package:task_flow/core/db/tables/projects.dart';
import 'package:task_flow/core/db/tables/reminders.dart';
import 'package:task_flow/core/db/tables/routine_logs.dart';
import 'package:task_flow/core/db/tables/routine_pauses.dart';
import 'package:task_flow/core/db/tables/routine_steps.dart';
import 'package:task_flow/core/db/tables/routines.dart';
import 'package:task_flow/core/db/tables/settings.dart';
import 'package:task_flow/core/db/tables/suggestion_snoozes.dart';
import 'package:task_flow/core/db/tables/tags.dart';
import 'package:task_flow/core/db/tables/tasks.dart';
import 'package:task_flow/core/db/tables/templates.dart';
import 'package:task_flow/core/db/tables/timer_sessions.dart';
import 'package:task_flow/core/db/tables/ui_state.dart';
import 'package:task_flow/core/db/tables/weekly_reviews.dart';
import 'package:task_flow/core/db/tables/workout_set_logs.dart';
import 'package:task_flow/core/settings/setting_scope.dart';

part 'app_database.g.dart';

/// The schema version of this build; must equal [AppDatabase.schemaVersion]
/// (drift_dev reads that getter literally, a test keeps the two together).
const int currentSchemaVersion = 14;

/// The single local database (DATA_MODEL). Every schema change bumps
/// [schemaVersion], adds a migration step and a migration test
/// (working guide §5).
@DriftDatabase(
  tables: [
    AppMeta,
    Settings,
    UiState,
    Projects,
    Tasks,
    ChecklistItems,
    Tags,
    TaskTags,
    Attachments,
    Routines,
    RoutineSteps,
    RoutineLogs,
    RoutinePauses,
    Templates,
    WorkoutSetLogs,
    DayPlans,
    TimerSessions,
    LockedDays,
    ProgressLogs,
    Reminders,
    SuggestionSnoozes,
    WeeklyReviews,
    PointsLedger,
    Rewards,
    Badges,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.projects);
        await m.createIndex(schema.projectsStatusOrder);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.tasks);
        await m.createIndex(schema.tasksProjectOrder);
        await m.createTable(schema.checklistItems);
        await m.createIndex(schema.checklistItemsTask);
        await m.createTable(schema.tags);
        await m.createTable(schema.taskTags);
      },
      from3To4: (m, schema) async {
        await m.createTable(schema.attachments);
        await m.createIndex(schema.attachmentsOwner);
      },
      from4To5: (m, schema) async {
        await m.createTable(schema.routines);
        await m.createIndex(schema.routinesActive);
        await m.createTable(schema.routineSteps);
        await m.createIndex(schema.routineStepsRoutine);
        await m.createTable(schema.routineLogs);
        await m.createIndex(schema.routineLogsRoutineDate);
        await m.createIndex(schema.routineLogsDate);
        await m.createTable(schema.routinePauses);
        await m.createTable(schema.templates);
      },
      from5To6: (m, schema) async {
        await m.createTable(schema.workoutSetLogs);
        await m.createIndex(schema.workoutSetLogsStepDate);
      },
      from6To7: (m, schema) async {
        await m.createTable(schema.dayPlans);
        await m.createIndex(schema.dayPlansDate);
      },
      from7To8: (m, schema) async {
        await m.createTable(schema.timerSessions);
        await m.createIndex(schema.timerSessionsState);
        await m.createIndex(schema.timerSessionsDate);
        await m.createIndex(schema.timerSessionsTarget);
      },
      from8To9: (m, schema) async {
        await m.createTable(schema.lockedDays);
        await m.createIndex(schema.lockedDaysRange);
      },
      from9To10: (m, schema) async {
        await m.createTable(schema.progressLogs);
        await m.createIndex(schema.progressLogsOwner);
      },
      from10To11: (m, schema) async {
        await m.addColumn(schema.tasks, schema.tasks.targetStart);
      },
      from11To12: (m, schema) async {
        await m.createTable(schema.reminders);
        await m.createIndex(schema.remindersDate);
      },
      from12To13: (m, schema) async {
        await m.createTable(schema.suggestionSnoozes);
        await m.createIndex(schema.suggestionSnoozesDate);
        await m.createTable(schema.weeklyReviews);
        await m.createIndex(schema.weeklyReviewsWeek);
      },
      from13To14: (m, schema) async {
        await m.createTable(schema.pointsLedger);
        await m.createIndex(schema.pointsLedgerRef);
        await m.createTable(schema.rewards);
        await m.createTable(schema.badges);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

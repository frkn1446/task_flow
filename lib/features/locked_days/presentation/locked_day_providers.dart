import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/features/locked_days/data/locked_day_repository.dart';
import 'package:task_flow/features/locked_days/domain/locked_day.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';

part 'locked_day_providers.g.dart';

@Riverpod(keepAlive: true)
LockedDayRepository lockedDayRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final meta = AppMetaStore(db);
  return LockedDayRepository(
    db,
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    () async => await meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
  );
}

/// The locked ranges, live.
@Riverpod(keepAlive: true)
Stream<List<LockedDay>> lockedDays(Ref ref) =>
    ref.watch(lockedDayRepositoryProvider).watchAll();

/// The ranges as the engines take them.
@riverpod
List<LockedRange> lockedRanges(Ref ref) => [
  for (final l in ref.watch(lockedDaysProvider).value ?? const <LockedDay>[])
    l.range,
];

/// The days routines stop on, for the engines' `lockedDays` arguments.
@riverpod
Set<LogicalDate> lockedDaySet(Ref ref) =>
    fullyLockedDays(ref.watch(lockedRangesProvider));

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/settings/settings.dart';

part 'today_provider.g.dart';

/// The current logical day (ENGINES §1): the calendar day, except before the
/// "day starts at" setting. It is read when first needed and again when that
/// setting changes; screens that stay open past midnight refresh it by
/// invalidating this provider.
@riverpod
LogicalDate today(Ref ref) {
  final clock = ref.watch(clockProvider);
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  return logicalDate(clock.now(), dayStartMinutes: dayStart);
}

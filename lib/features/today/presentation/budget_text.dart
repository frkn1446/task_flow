import 'package:task_flow/core/engines/budget/budget.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The texts about the time of a day, the same on every surface (DNT-34 C5).
extension BudgetTexts on AppLocalizations {
  String _d(int minutes) => formatMinutes(Minutes(minutes));

  /// "21:30'da": [minuteOfDay] with its ending.
  String atTime(int minuteOfDay, {required bool clock12}) => budgetAtTime(
    timeOfDayText(this, minuteOfDay, clock12: clock12),
    atTimeSuffix(minuteOfDay),
  );

  /// "Kalan 1 sa 40 dk · 21:30'da biter"; only the open items nobody timed:
  /// "2 işin süresi yok"; everything closed: "Bugünün işleri bitti"; an
  /// empty day has no line.
  String? budgetHeadline(
    BudgetResult r, {
    required bool hasItems,
    required bool clock12,
  }) {
    if (r.remainingWork > 0) {
      return budgetLine(
        _d(r.remainingWork),
        atTime(r.finishMinute, clock12: clock12),
      );
    }
    if (r.untimed > 0) return budgetUntimed(r.untimed);
    if (r.open > 0) return budgetOnlyRest;
    return hasItems ? budgetAllDone : null;
  }

  /// "Rutin 40 dk · İş 1 sa · 2 işin süresi yok", or `null`.
  String? budgetDetail(BudgetResult r) {
    if (r.remainingWork == 0) return null;
    return [
      if (r.routines > 0) budgetRoutinePart(_d(r.routines)),
      if (r.jobs > 0) budgetJobPart(_d(r.jobs)),
      if (r.untimed > 0) budgetUntimed(r.untimed),
    ].join(' · ');
  }

  /// "Bugüne 40 dk fazla", or `null` when it fits.
  String? budgetWarning(BudgetResult r) =>
      r.mayNotFinish ? budgetExcess(_d(r.excess)) : null;
}

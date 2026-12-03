/// What a timer session is about, for display (notification and screen).
class TimerTargetInfo {
  const new({required this.title, this.subtitle, this.estimateMin});

  final String title;

  /// The project of a task, the routine of a step.
  final String? subtitle;

  /// The estimate that seeds the planned time.
  final int? estimateMin;
}

class SetSpec {
  final int targetReps;
  final bool isMaxOut;
  final int restSeconds;

  const SetSpec({
    required this.targetReps,
    required this.isMaxOut,
    required this.restSeconds,
  });
}

class ScheduleSession {
  final int week;
  final int day;
  final List<SetSpec> sets;

  const ScheduleSession({
    required this.week,
    required this.day,
    required this.sets,
  });

  int get totalTargetReps => sets.fold(0, (sum, s) => sum + s.targetReps);

  String get label => 'Week $week · Day $day';
}

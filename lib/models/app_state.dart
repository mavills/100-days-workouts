class MethodState {
  final int? initialTestMax;
  final int? tier;
  final int? tierRecordedAtSession;
  final int currentSessionIndex;
  final DateTime? completedAt;

  const MethodState({
    required this.initialTestMax,
    this.tier,
    this.tierRecordedAtSession,
    required this.currentSessionIndex,
    this.completedAt,
  });

  MethodState copyWith({
    Object? initialTestMax = _sentinel,
    Object? tier = _sentinel,
    Object? tierRecordedAtSession = _sentinel,
    int? currentSessionIndex,
    Object? completedAt = _sentinel,
  }) =>
      MethodState(
        initialTestMax: initialTestMax == _sentinel
            ? this.initialTestMax
            : initialTestMax as int?,
        tier: tier == _sentinel ? this.tier : tier as int?,
        tierRecordedAtSession: tierRecordedAtSession == _sentinel
            ? this.tierRecordedAtSession
            : tierRecordedAtSession as int?,
        currentSessionIndex: currentSessionIndex ?? this.currentSessionIndex,
        completedAt: completedAt == _sentinel
            ? this.completedAt
            : completedAt as DateTime?,
      );

  Map<String, dynamic> toJson() => {
        'initialTestMax': initialTestMax,
        'tier': tier,
        'tierRecordedAtSession': tierRecordedAtSession,
        'currentSessionIndex': currentSessionIndex,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory MethodState.fromJson(Map<String, dynamic> json) => MethodState(
        initialTestMax: json['initialTestMax'] as int?,
        tier: json['tier'] as int?,
        tierRecordedAtSession: json['tierRecordedAtSession'] as int?,
        currentSessionIndex: json['currentSessionIndex'] as int,
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.parse(json['completedAt'] as String),
      );
}

class LoggedSet {
  final int targetReps;
  final int actualReps;

  const LoggedSet({required this.targetReps, required this.actualReps});

  Map<String, dynamic> toJson() => {
        'targetReps': targetReps,
        'actualReps': actualReps,
      };

  factory LoggedSet.fromJson(Map<String, dynamic> json) => LoggedSet(
        targetReps: json['targetReps'] as int,
        actualReps: json['actualReps'] as int,
      );
}

class LoggedSession {
  final String method;
  final int scheduleIndex;
  final DateTime startedAt;
  final DateTime completedAt;
  final List<LoggedSet> sets;

  const LoggedSession({
    required this.method,
    required this.scheduleIndex,
    required this.startedAt,
    required this.completedAt,
    required this.sets,
  });

  int get totalActualReps => sets.fold(0, (sum, s) => sum + s.actualReps);

  Map<String, dynamic> toJson() => {
        'method': method,
        'scheduleIndex': scheduleIndex,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt.toIso8601String(),
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  factory LoggedSession.fromJson(Map<String, dynamic> json) => LoggedSession(
        method: json['method'] as String,
        scheduleIndex: json['scheduleIndex'] as int,
        startedAt: DateTime.parse(json['startedAt'] as String),
        completedAt: DateTime.parse(json['completedAt'] as String),
        sets: (json['sets'] as List<dynamic>)
            .map((e) => LoggedSet.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class AppState {
  final int version;
  final MethodState pushups;
  final MethodState pullups;
  final List<LoggedSession> history;

  const AppState({
    required this.version,
    required this.pushups,
    required this.pullups,
    required this.history,
  });

  factory AppState.empty() => const AppState(
        version: 1,
        pushups: MethodState(initialTestMax: null, currentSessionIndex: -1),
        pullups: MethodState(initialTestMax: null, currentSessionIndex: -1),
        history: [],
      );

  AppState copyWith({
    MethodState? pushups,
    MethodState? pullups,
    List<LoggedSession>? history,
  }) =>
      AppState(
        version: version,
        pushups: pushups ?? this.pushups,
        pullups: pullups ?? this.pullups,
        history: history ?? this.history,
      );

  Map<String, dynamic> toJson() => {
        'version': version,
        'pushups': pushups.toJson(),
        'pullups': pullups.toJson(),
        'history': history.map((s) => s.toJson()).toList(),
      };

  factory AppState.fromJson(Map<String, dynamic> json) => AppState(
        version: json['version'] as int? ?? 1,
        pushups: MethodState.fromJson(json['pushups'] as Map<String, dynamic>),
        pullups: MethodState.fromJson(json['pullups'] as Map<String, dynamic>),
        history: (json['history'] as List<dynamic>)
            .map((e) => LoggedSession.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

const Object _sentinel = Object();

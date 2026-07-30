import 'package:flutter/material.dart';

class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.xp,
    required this.minutes,
    required this.occurredAt,
  });

  final String id;
  final String type;
  final String title;
  final int xp;
  final int minutes;
  final DateTime occurredAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'xp': xp,
    'minutes': minutes,
    'occurredAt': occurredAt.toIso8601String(),
  };

  factory ActivityEntry.fromJson(Map<String, dynamic> json) => ActivityEntry(
    id: json['id'] as String? ?? '',
    type: json['type'] as String? ?? 'activity',
    title: json['title'] as String? ?? 'Activité',
    xp: json['xp'] as int? ?? 0,
    minutes: json['minutes'] as int? ?? 0,
    occurredAt:
        DateTime.tryParse(json['occurredAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}

class AppState {
  const AppState({
    this.onboardingComplete = false,
    this.initialLevel = 'Grand débutant',
    this.themeMode = ThemeMode.system,
    this.textScale = 1,
    this.dailyGoalMinutes = 15,
    this.completedLessonIds = const {},
    this.completedExerciseIds = const {},
    this.completedProjectIds = const {},
    this.completedProjectStepIds = const {},
    this.favoriteIds = const {},
    this.quizScores = const {},
    this.totalXp = 0,
    this.streakDays = 0,
    this.totalLearningMinutes = 0,
    this.dailyMinutes = const {},
    this.dailyGoalAwardedDates = const {},
    this.activityHistory = const [],
    this.searchHistory = const [],
    this.reminderEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.reminderDays = const {1, 2, 3, 4, 5},
    this.animationsEnabled = true,
    this.soundsEnabled = false,
    this.localeCode = 'fr',
    this.lastLessonId,
    this.lastLocation = '/dashboard',
    this.lastActivityDate,
  });

  final bool onboardingComplete;
  final String initialLevel;
  final ThemeMode themeMode;
  final double textScale;
  final int dailyGoalMinutes;
  final Set<String> completedLessonIds;
  final Set<String> completedExerciseIds;
  final Set<String> completedProjectIds;
  final Map<String, Set<String>> completedProjectStepIds;
  final Set<String> favoriteIds;
  final Map<String, int> quizScores;
  final int totalXp;
  final int streakDays;
  final int totalLearningMinutes;
  final Map<String, int> dailyMinutes;
  final Set<String> dailyGoalAwardedDates;
  final List<ActivityEntry> activityHistory;
  final List<String> searchHistory;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final Set<int> reminderDays;
  final bool animationsEnabled;
  final bool soundsEnabled;
  final String localeCode;
  final String? lastLessonId;
  final String lastLocation;
  final DateTime? lastActivityDate;

  int get currentLevel => levelForXp(totalXp);

  int get xpForCurrentLevel => xpThresholdForLevel(currentLevel);

  int get xpForNextLevel => xpThresholdForLevel(currentLevel + 1);

  double get levelProgress {
    final range = xpForNextLevel - xpForCurrentLevel;
    return range <= 0 ? 0 : (totalXp - xpForCurrentLevel) / range;
  }

  int minutesForDate(DateTime date) => dailyMinutes[dateKey(date)] ?? 0;

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static int levelForXp(int xp) {
    if (xp < 100) return 1;
    if (xp < 250) return 2;
    if (xp < 500) return 3;
    if (xp < 900) return 4;
    return 5 + ((xp - 900) ~/ 500);
  }

  static int xpThresholdForLevel(int level) => switch (level) {
    <= 1 => 0,
    2 => 100,
    3 => 250,
    4 => 500,
    5 => 900,
    _ => 900 + ((level - 5) * 500),
  };

  AppState copyWith({
    bool? onboardingComplete,
    String? initialLevel,
    ThemeMode? themeMode,
    double? textScale,
    int? dailyGoalMinutes,
    Set<String>? completedLessonIds,
    Set<String>? completedExerciseIds,
    Set<String>? completedProjectIds,
    Map<String, Set<String>>? completedProjectStepIds,
    Set<String>? favoriteIds,
    Map<String, int>? quizScores,
    int? totalXp,
    int? streakDays,
    int? totalLearningMinutes,
    Map<String, int>? dailyMinutes,
    Set<String>? dailyGoalAwardedDates,
    List<ActivityEntry>? activityHistory,
    List<String>? searchHistory,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    Set<int>? reminderDays,
    bool? animationsEnabled,
    bool? soundsEnabled,
    String? localeCode,
    String? lastLessonId,
    String? lastLocation,
    DateTime? lastActivityDate,
  }) => AppState(
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    initialLevel: initialLevel ?? this.initialLevel,
    themeMode: themeMode ?? this.themeMode,
    textScale: textScale ?? this.textScale,
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    completedLessonIds: completedLessonIds ?? this.completedLessonIds,
    completedExerciseIds: completedExerciseIds ?? this.completedExerciseIds,
    completedProjectIds: completedProjectIds ?? this.completedProjectIds,
    completedProjectStepIds:
        completedProjectStepIds ?? this.completedProjectStepIds,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    quizScores: quizScores ?? this.quizScores,
    totalXp: totalXp ?? this.totalXp,
    streakDays: streakDays ?? this.streakDays,
    totalLearningMinutes: totalLearningMinutes ?? this.totalLearningMinutes,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    dailyGoalAwardedDates: dailyGoalAwardedDates ?? this.dailyGoalAwardedDates,
    activityHistory: activityHistory ?? this.activityHistory,
    searchHistory: searchHistory ?? this.searchHistory,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    reminderDays: reminderDays ?? this.reminderDays,
    animationsEnabled: animationsEnabled ?? this.animationsEnabled,
    soundsEnabled: soundsEnabled ?? this.soundsEnabled,
    localeCode: localeCode ?? this.localeCode,
    lastLessonId: lastLessonId ?? this.lastLessonId,
    lastLocation: lastLocation ?? this.lastLocation,
    lastActivityDate: lastActivityDate ?? this.lastActivityDate,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': 2,
    'onboardingComplete': onboardingComplete,
    'initialLevel': initialLevel,
    'themeMode': themeMode.name,
    'textScale': textScale,
    'dailyGoalMinutes': dailyGoalMinutes,
    'completedLessonIds': completedLessonIds.toList(),
    'completedExerciseIds': completedExerciseIds.toList(),
    'completedProjectIds': completedProjectIds.toList(),
    'completedProjectStepIds': completedProjectStepIds.map(
      (key, value) => MapEntry(key, value.toList()),
    ),
    'favoriteIds': favoriteIds.toList(),
    'quizScores': quizScores,
    'totalXp': totalXp,
    'streakDays': streakDays,
    'totalLearningMinutes': totalLearningMinutes,
    'dailyMinutes': dailyMinutes,
    'dailyGoalAwardedDates': dailyGoalAwardedDates.toList(),
    'activityHistory': activityHistory.map((item) => item.toJson()).toList(),
    'searchHistory': searchHistory,
    'reminderEnabled': reminderEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'reminderDays': reminderDays.toList(),
    'animationsEnabled': animationsEnabled,
    'soundsEnabled': soundsEnabled,
    'localeCode': localeCode,
    'lastLessonId': lastLessonId,
    'lastLocation': lastLocation,
    'lastActivityDate': lastActivityDate?.toIso8601String(),
  };

  factory AppState.fromJson(Map<String, dynamic> json) {
    final projectSteps = <String, Set<String>>{};
    final rawSteps = json['completedProjectStepIds'];
    if (rawSteps is Map) {
      for (final entry in rawSteps.entries) {
        projectSteps[entry.key.toString()] = Set<String>.from(
          entry.value as List? ?? [],
        );
      }
    }
    return AppState(
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      initialLevel: json['initialLevel'] as String? ?? 'Grand débutant',
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      textScale: (json['textScale'] as num?)?.toDouble() ?? 1,
      dailyGoalMinutes: json['dailyGoalMinutes'] as int? ?? 15,
      completedLessonIds: Set<String>.from(
        json['completedLessonIds'] as List? ?? [],
      ),
      completedExerciseIds: Set<String>.from(
        json['completedExerciseIds'] as List? ?? [],
      ),
      completedProjectIds: Set<String>.from(
        json['completedProjectIds'] as List? ?? [],
      ),
      completedProjectStepIds: projectSteps,
      favoriteIds: Set<String>.from(json['favoriteIds'] as List? ?? []),
      quizScores: Map<String, int>.from(json['quizScores'] as Map? ?? {}),
      totalXp: json['totalXp'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 0,
      totalLearningMinutes: json['totalLearningMinutes'] as int? ?? 0,
      dailyMinutes: Map<String, int>.from(json['dailyMinutes'] as Map? ?? {}),
      dailyGoalAwardedDates: Set<String>.from(
        json['dailyGoalAwardedDates'] as List? ?? [],
      ),
      activityHistory: (json['activityHistory'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) => ActivityEntry.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      searchHistory: List<String>.from(json['searchHistory'] as List? ?? []),
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      reminderHour: json['reminderHour'] as int? ?? 19,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      reminderDays: Set<int>.from(
        json['reminderDays'] as List? ?? [1, 2, 3, 4, 5],
      ),
      animationsEnabled: json['animationsEnabled'] as bool? ?? true,
      soundsEnabled: json['soundsEnabled'] as bool? ?? false,
      localeCode: json['localeCode'] as String? ?? 'fr',
      lastLessonId: json['lastLessonId'] as String?,
      lastLocation: json['lastLocation'] as String? ?? '/dashboard',
      lastActivityDate: DateTime.tryParse(
        json['lastActivityDate'] as String? ?? '',
      ),
    );
  }
}

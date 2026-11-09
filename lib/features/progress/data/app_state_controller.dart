import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/notification_service.dart';
import '../domain/app_state.dart';
import '../domain/progress_engine.dart';
import 'local_store.dart';

final appStateProvider = NotifierProvider<AppStateController, AppState>(
  AppStateController.new,
);

class AppStateController extends Notifier<AppState> {
  late LocalStore _store;

  @override
  AppState build() {
    _store = ref.read(localStoreProvider);
    final saved = _store.readState();
    if (saved == null) return const AppState();
    try {
      final restored = AppState.fromJson(saved);
      return restored.copyWith(
        streakDays: ProgressEngine.calculateStreak(
          restored.dailyMinutes.keys,
          DateTime.now(),
        ),
      );
    } on Object {
      return const AppState();
    }
  }

  void completeOnboarding(String level) {
    state = state.copyWith(onboardingComplete: true, initialLevel: level);
    _save();
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _save();
  }

  void setTextScale(double scale) {
    state = state.copyWith(
      textScale: scale.clamp(AppState.minTextScale, AppState.maxTextScale),
    );
    _save();
  }

  void setDailyGoal(int minutes) {
    state = state.copyWith(
      dailyGoalMinutes: minutes.clamp(
        AppState.minDailyGoal,
        AppState.maxDailyGoal,
      ),
    );
    _save();
  }

  void setAnimationsEnabled({required bool enabled}) {
    state = state.copyWith(animationsEnabled: enabled);
    _save();
  }

  void setSoundsEnabled({required bool enabled}) {
    state = state.copyWith(soundsEnabled: enabled);
    _save();
  }

  void setLocale(String localeCode) {
    if (!AppState.supportedLocaleCodes.contains(localeCode)) return;
    state = state.copyWith(localeCode: localeCode);
    _save();
  }

  void setReminder({
    required bool enabled,
    int? hour,
    int? minute,
    Set<int>? days,
  }) {
    state = state.copyWith(
      reminderEnabled: enabled,
      reminderHour: hour,
      reminderMinute: minute,
      reminderDays: days,
    );
    _save();
  }

  void openLesson(String id) {
    state = state.copyWith(lastLessonId: id);
    _save();
  }

  void completeLesson(String id, int minutes, {String? title}) {
    if (state.completedLessonIds.contains(id)) return;
    final base = state.copyWith(
      completedLessonIds: {...state.completedLessonIds, id},
      lastLessonId: id,
    );
    state = _recordActivity(
      base: base,
      id: id,
      type: 'lesson',
      title: title ?? 'Leçon terminée',
      xp: 20,
      minutes: minutes,
    );
    _save();
  }

  void completeExercise(String id, {String? title}) {
    if (state.completedExerciseIds.contains(id)) return;
    final base = state.copyWith(
      completedExerciseIds: {...state.completedExerciseIds, id},
    );
    state = _recordActivity(
      base: base,
      id: id,
      type: 'exercise',
      title: title ?? 'Exercice réussi',
      xp: 10,
      minutes: 5,
    );
    _save();
  }

  void toggleProjectStep(String projectId, int stepIndex, String title) {
    final stepId = '$projectId:$stepIndex';
    final current = {...?state.completedProjectStepIds[projectId]};
    final wasCompleted = current.contains(stepId);
    wasCompleted ? current.remove(stepId) : current.add(stepId);
    final projectSteps = {...state.completedProjectStepIds, projectId: current};
    final alreadyRewarded = state.rewardedProjectStepIds.contains(stepId);
    final base = state.copyWith(
      completedProjectStepIds: projectSteps,
      rewardedProjectStepIds: {...state.rewardedProjectStepIds, stepId},
    );
    state = wasCompleted || alreadyRewarded
        ? base
        : _recordActivity(
            base: base,
            id: stepId,
            type: 'projectStep',
            title: title,
            xp: 0,
            minutes: 5,
          );
    _save();
  }

  void completeProject(String id, {required int xp, String? title}) {
    if (state.completedProjectIds.contains(id)) return;
    final base = state.copyWith(
      completedProjectIds: {...state.completedProjectIds, id},
    );
    state = _recordActivity(
      base: base,
      id: id,
      type: 'project',
      title: title ?? 'Projet terminé',
      xp: xp,
      minutes: 15,
    );
    _save();
  }

  void saveQuizScore(String moduleId, int score, {String? title}) {
    final previous = state.quizScores[moduleId] ?? 0;
    final firstCompletion = !state.quizScores.containsKey(moduleId);
    final masteryReached = score >= 90 && previous < 90;
    final xp = (firstCompletion ? 50 : 0) + (masteryReached ? 30 : 0);
    final base = state.copyWith(
      quizScores: {
        ...state.quizScores,
        moduleId: score > previous ? score : previous,
      },
    );
    state = _recordActivity(
      base: base,
      id: '$moduleId-${DateTime.now().millisecondsSinceEpoch}',
      type: 'quiz',
      title: title ?? 'Quiz terminé · $score %',
      xp: xp,
      minutes: 5,
    );
    _save();
  }

  void toggleFavorite(String id) {
    final favorites = {...state.favoriteIds};
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    state = state.copyWith(favoriteIds: favorites);
    _save();
  }

  void addSearch(String query) {
    final clean = query.trim();
    if (clean.length < 2) return;
    final history = [
      clean,
      ...state.searchHistory.where(
        (item) => item.toLowerCase() != clean.toLowerCase(),
      ),
    ].take(10).toList();
    state = state.copyWith(searchHistory: history);
    _save();
  }

  void removeSearch(String query) {
    state = state.copyWith(
      searchHistory: state.searchHistory
          .where((item) => item != query)
          .toList(),
    );
    _save();
  }

  void clearSearchHistory() {
    state = state.copyWith(searchHistory: const []);
    _save();
  }

  Future<void> reset() async {
    // Sans cela, les rappels déjà planifiés continueraient d'arriver alors
    // que l'état réinitialisé les affiche comme désactivés.
    await ref.read(notificationServiceProvider).cancelReminders();
    await _store.clear();
    state = const AppState();
  }

  Future<void> importState(Map<String, dynamic> json) async {
    final imported = AppState.fromJson(json);
    state = imported.copyWith(
      streakDays: ProgressEngine.calculateStreak(
        imported.dailyMinutes.keys,
        DateTime.now(),
      ),
    );
    _save();
    await _syncReminders();
  }

  /// Aligne les notifications planifiées sur l'état courant. Si la
  /// planification échoue (plateforme non prise en charge, autorisation
  /// absente), l'état affiche les rappels comme désactivés.
  Future<void> _syncReminders() async {
    final notifications = ref.read(notificationServiceProvider);
    if (!state.reminderEnabled) {
      await notifications.cancelReminders();
      return;
    }
    final scheduled = await notifications.scheduleWeekly(
      hour: state.reminderHour,
      minute: state.reminderMinute,
      weekdays: state.reminderDays,
    );
    if (!scheduled) setReminder(enabled: false);
  }

  AppState _recordActivity({
    required AppState base,
    required String id,
    required String type,
    required String title,
    required int xp,
    required int minutes,
  }) {
    final now = DateTime.now();
    final today = AppState.dateKey(now);
    final previousMinutes = base.dailyMinutes[today] ?? 0;
    final newMinutes = previousMinutes + minutes;
    final dailyMinutes = {...base.dailyMinutes, today: newMinutes};
    final awardedDates = {...base.dailyGoalAwardedDates};
    final goalReached =
        previousMinutes < base.dailyGoalMinutes &&
        newMinutes >= base.dailyGoalMinutes &&
        !awardedDates.contains(today);
    if (goalReached) awardedDates.add(today);
    final goalXp = goalReached ? 25 : 0;
    final entries = [
      ActivityEntry(
        id: '${now.microsecondsSinceEpoch}-$id',
        type: type,
        title: title,
        xp: xp,
        minutes: minutes,
        occurredAt: now,
      ),
      if (goalReached)
        ActivityEntry(
          id: '${now.microsecondsSinceEpoch}-daily-goal',
          type: 'dailyGoal',
          title: 'Objectif quotidien atteint',
          xp: 25,
          minutes: 0,
          occurredAt: now,
        ),
      ...base.activityHistory,
    ].take(100).toList();
    return base.copyWith(
      totalXp: base.totalXp + xp + goalXp,
      totalLearningMinutes: base.totalLearningMinutes + minutes,
      dailyMinutes: dailyMinutes,
      dailyGoalAwardedDates: awardedDates,
      activityHistory: entries,
      lastActivityDate: now,
      streakDays: ProgressEngine.calculateStreak(dailyMinutes.keys, now),
    );
  }

  void _save() {
    // L'état en mémoire reste la référence : un échec d'écriture est signalé
    // sans interrompre l'interface, et la prochaine action réessaiera.
    unawaited(
      _store.writeState(state.toJson()).catchError((Object error) {
        debugPrint('Sauvegarde de la progression impossible : $error');
      }),
    );
  }
}

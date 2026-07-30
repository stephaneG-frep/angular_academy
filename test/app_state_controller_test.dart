import 'package:angular_academy/features/progress/data/app_state_controller.dart';
import 'package:angular_academy/features/progress/data/local_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('attribue les XP une seule fois et persiste les actions', () {
    final store = MemoryLocalStore();
    final container = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    final controller = container.read(appStateProvider.notifier);
    controller.completeLesson('lesson-1', 15);
    controller.completeLesson('lesson-1', 15);
    controller.completeExercise('exercise-1');
    controller.saveQuizScore('web', 100);
    controller.saveQuizScore('web', 100);

    final state = container.read(appStateProvider);
    expect(state.totalXp, 20 + 10 + 50 + 30 + 25);
    expect(state.totalLearningMinutes, 30);
    expect(state.streakDays, 1);
    expect(state.dailyGoalAwardedDates, hasLength(1));
    expect(state.activityHistory, hasLength(5));
    expect(store.value, isNotNull);
    expect(store.value!['totalXp'], 135);
  });

  test('sauvegarde chaque étape de projet', () {
    final store = MemoryLocalStore();
    final container = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    final controller = container.read(appStateProvider.notifier);
    controller.toggleProjectStep('counter', 0, 'Créer le composant');
    controller.toggleProjectStep('counter', 1, 'Ajouter le signal');

    expect(
      container.read(appStateProvider).completedProjectStepIds['counter'],
      {'counter:0', 'counter:1'},
    );
  });
}

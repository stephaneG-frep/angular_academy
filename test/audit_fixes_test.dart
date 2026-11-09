import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:angular_academy/app/app_info.dart';
import 'package:angular_academy/core/services/notification_service.dart';
import 'package:angular_academy/features/learning/data/learning_repository.dart';
import 'package:angular_academy/features/learning/domain/learning_models.dart';
import 'package:angular_academy/features/progress/data/app_state_controller.dart';
import 'package:angular_academy/features/progress/data/local_store.dart';
import 'package:angular_academy/features/progress/domain/app_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.canSchedule = true});

  @override
  final bool canSchedule;
  int cancelCount = 0;
  int scheduleCount = 0;

  @override
  Future<void> cancelReminders() async => cancelCount++;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> scheduleWeekly({
    required int hour,
    required int minute,
    required Set<int> weekdays,
  }) async {
    scheduleCount++;
    return canSchedule;
  }

  @override
  Future<bool> showTest() async => true;

  @override
  Stream<String> get selectedRoutes => const Stream.empty();
}

ProviderContainer _container(FakeNotificationService notifications) {
  final container = ProviderContainer(
    overrides: [
      localStoreProvider.overrideWithValue(MemoryLocalStore()),
      notificationServiceProvider.overrideWithValue(notifications),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('mélange des options de quiz', () {
    const question = QuizQuestion(
      id: 'q',
      question: 'Question ?',
      options: ['bonne', 'b', 'c', 'd'],
      correctIndex: 0,
      explanation: '',
    );

    test('l’index correct suit toujours la bonne réponse', () {
      for (var seed = 0; seed < 50; seed++) {
        final shuffled = question.withShuffledOptions(Random(seed));
        expect(shuffled.options.toSet(), question.options.toSet());
        expect(shuffled.options[shuffled.correctIndex], 'bonne');
      }
    });

    test('la bonne réponse n’est pas toujours en première position', () {
      final positions = {
        for (var seed = 0; seed < 50; seed++)
          question.withShuffledOptions(Random(seed)).correctIndex,
      };
      expect(positions.length, greaterThan(1));
    });
  });

  group('validation des données importées', () {
    test('ramène les valeurs hors bornes dans les limites de l’interface', () {
      final state = AppState.fromJson({
        'textScale': 10,
        'dailyGoalMinutes': 0,
        'localeCode': 'de',
        'reminderHour': 42,
        'reminderMinute': -3,
        'reminderDays': [0, 9, 'x'],
        'quizScores': {'web': 250},
        'totalXp': -100,
      });

      expect(state.textScale, AppState.maxTextScale);
      expect(state.dailyGoalMinutes, AppState.minDailyGoal);
      expect(state.localeCode, 'fr');
      expect(state.reminderHour, 19);
      expect(state.reminderMinute, 0);
      expect(state.reminderDays, {1, 2, 3, 4, 5});
      expect(state.quizScores['web'], 100);
      expect(state.totalXp, 0);
    });

    test('arrondit l’objectif quotidien au cran du curseur', () {
      expect(AppState.fromJson({'dailyGoalMinutes': 23}).dailyGoalMinutes, 25);
      expect(AppState.fromJson({'dailyGoalMinutes': 500}).dailyGoalMinutes, 60);
    });

    test('conserve les valeurs valides', () {
      const original = AppState(
        textScale: 1.2,
        dailyGoalMinutes: 30,
        localeCode: 'en',
        reminderHour: 8,
        reminderMinute: 30,
        reminderDays: {6, 7},
      );
      final restored = AppState.fromJson(original.toJson());
      expect(restored.textScale, 1.2);
      expect(restored.dailyGoalMinutes, 30);
      expect(restored.localeCode, 'en');
      expect(restored.reminderHour, 8);
      expect(restored.reminderMinute, 30);
      expect(restored.reminderDays, {6, 7});
    });
  });

  group('rappels', () {
    test('la réinitialisation annule les rappels planifiés', () async {
      final notifications = FakeNotificationService();
      final container = _container(notifications);
      final controller = container.read(appStateProvider.notifier);
      controller.setReminder(enabled: true);

      await controller.reset();

      expect(notifications.cancelCount, 1);
      expect(container.read(appStateProvider).reminderEnabled, isFalse);
    });

    test('un import avec rappels les planifie', () async {
      final notifications = FakeNotificationService();
      final container = _container(notifications);

      await container
          .read(appStateProvider.notifier)
          .importState(const AppState(reminderEnabled: true).toJson());

      expect(notifications.scheduleCount, 1);
      expect(container.read(appStateProvider).reminderEnabled, isTrue);
    });

    test(
      'un import désactive les rappels si la planification échoue',
      () async {
        final notifications = FakeNotificationService(canSchedule: false);
        final container = _container(notifications);

        await container
            .read(appStateProvider.notifier)
            .importState(const AppState(reminderEnabled: true).toJson());

        expect(container.read(appStateProvider).reminderEnabled, isFalse);
      },
    );

    test('un import sans rappels annule ceux déjà planifiés', () async {
      final notifications = FakeNotificationService();
      final container = _container(notifications);

      await container
          .read(appStateProvider.notifier)
          .importState(const AppState().toJson());

      expect(notifications.cancelCount, 1);
    });
  });

  group('identifiants de leçon figés', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('chaque entrée du syllabus porte un identifiant unique', () {
      final syllabus =
          jsonDecode(File('assets/data/syllabus.json').readAsStringSync())
              as Map<String, dynamic>;
      final entries = syllabus.values.expand((list) => list as List).toList();
      final ids = entries.map((entry) => (entry as Map)['id']).toList();
      expect(ids.every((id) => id is String && id.isNotEmpty), isTrue);
      expect(ids.toSet(), hasLength(ids.length));
    });

    testWidgets('les identifiants historiques restent valides', (tester) async {
      final catalog = await const LearningRepository().load();
      // Identifiants déjà enregistrés chez les utilisateurs : les renommer
      // ferait perdre progression et favoris.
      for (final id in const [
        'web-intro',
        'typescript-g-n-riques',
        'components-r-f-rences-de-template',
        'web-npm-scripts-et-d-pendances',
      ]) {
        expect(catalog.lessonById(id), isNotNull, reason: id);
      }
    });
  });

  group('gamification', () {
    test('une étape décochée puis recochée ne rapporte qu’une fois', () {
      final container = _container(FakeNotificationService());
      final controller = container.read(appStateProvider.notifier);

      controller.toggleProjectStep('counter', 0, 'Étape');
      controller.toggleProjectStep('counter', 0, 'Étape');
      controller.toggleProjectStep('counter', 0, 'Étape');

      final state = container.read(appStateProvider);
      expect(state.totalLearningMinutes, 5);
      expect(state.completedProjectStepIds['counter'], {'counter:0'});
    });

    test('les anciennes sauvegardes considèrent les étapes cochées comme '
        'récompensées', () {
      final state = AppState.fromJson({
        'completedProjectStepIds': {
          'counter': ['counter:0'],
        },
      });
      expect(state.rewardedProjectStepIds, {'counter:0'});
    });

    test('un projet rapporte l’XP annoncée', () {
      final container = _container(FakeNotificationService());
      container
          .read(appStateProvider.notifier)
          .completeProject('jobtracker', xp: 700);
      final project = container
          .read(appStateProvider)
          .activityHistory
          .firstWhere((entry) => entry.type == 'project');
      expect(project.xp, 700);
    });
  });

  test('la version affichée correspond au pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([^+\s]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });
}

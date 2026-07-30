import 'package:angular_academy/features/progress/domain/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calcul du niveau', () {
    test('respecte les quatre premiers seuils', () {
      expect(AppState.levelForXp(0), 1);
      expect(AppState.levelForXp(99), 1);
      expect(AppState.levelForXp(100), 2);
      expect(AppState.levelForXp(249), 2);
      expect(AppState.levelForXp(250), 3);
      expect(AppState.levelForXp(500), 4);
      expect(AppState.levelForXp(900), 5);
      expect(AppState.levelForXp(1400), 6);
    });
  });

  test('sérialise et restaure la progression', () {
    const original = AppState(
      onboardingComplete: true,
      themeMode: ThemeMode.dark,
      completedLessonIds: {'lesson-1'},
      totalXp: 120,
      lastLessonId: 'lesson-1',
    );
    final restored = AppState.fromJson(original.toJson());

    expect(restored.onboardingComplete, isTrue);
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.completedLessonIds, contains('lesson-1'));
    expect(restored.totalXp, 120);
    expect(restored.currentLevel, 2);
  });
}

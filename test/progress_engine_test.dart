import 'package:angular_academy/features/progress/domain/progress_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('série quotidienne', () {
    final now = DateTime(2026, 7, 30, 18);

    test('compte les jours consécutifs jusqu’à aujourd’hui', () {
      expect(
        ProgressEngine.calculateStreak(const {
          '2026-07-28',
          '2026-07-29',
          '2026-07-30',
        }, now),
        3,
      );
    });

    test('tolère que la session du jour ne soit pas encore faite', () {
      expect(
        ProgressEngine.calculateStreak(const {
          '2026-07-27',
          '2026-07-28',
          '2026-07-29',
        }, now),
        3,
      );
    });

    test('remet la série à zéro après un jour manqué', () {
      expect(
        ProgressEngine.calculateStreak(const {'2026-07-27', '2026-07-28'}, now),
        0,
      );
    });
  });
}

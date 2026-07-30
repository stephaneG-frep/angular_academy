import 'app_state.dart';

abstract final class ProgressEngine {
  static int calculateStreak(Iterable<String> activeDateKeys, DateTime now) {
    final active = activeDateKeys.toSet();
    if (active.isEmpty) return 0;
    final today = DateTime(now.year, now.month, now.day);
    var cursor = today;
    if (!active.contains(AppState.dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!active.contains(AppState.dateKey(cursor))) return 0;
    }
    var streak = 0;
    while (active.contains(AppState.dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

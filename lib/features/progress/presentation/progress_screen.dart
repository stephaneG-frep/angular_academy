import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../progress/data/app_state_controller.dart';
import '../../progress/domain/app_state.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final badges = _badges(state);
    return ContentLayout(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Votre progression',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFDD0031), Color(0xFF6A1B9A)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white,
                  child: Text(
                    '${state.currentLevel}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFFB71C1C),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NIVEAU ACTUEL',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${state.totalXp} XP',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      Text(
                        '${state.totalLearningMinutes} minutes d’apprentissage',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: state.levelProgress.clamp(0, 1),
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${state.xpForNextLevel - state.totalXp} XP avant le niveau suivant',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          GridView.count(
            crossAxisCount: MediaQuery.sizeOf(context).width < 520 ? 2 : 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.45,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _ProgressMetric(
                value: '${state.completedLessonIds.length}',
                label: 'Leçons',
                icon: Icons.school_outlined,
              ),
              _ProgressMetric(
                value: '${state.completedExerciseIds.length}',
                label: 'Exercices',
                icon: Icons.code,
              ),
              _ProgressMetric(
                value: '${state.quizScores.length}',
                label: 'Quiz',
                icon: Icons.quiz_outlined,
              ),
              _ProgressMetric(
                value: '${state.completedProjectIds.length}',
                label: 'Projets',
                icon: Icons.rocket_launch_outlined,
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            'Les 7 derniers jours',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _WeeklyChart(state: state),
          if (state.activityHistory.isNotEmpty) ...[
            const SizedBox(height: 26),
            Text(
              'Historique d’activité',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ...state.activityHistory
                .take(12)
                .map(
                  (activity) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(_iconForActivity(activity.type)),
                        ),
                        title: Text(activity.title),
                        subtitle: Text(
                          '${_formatDate(activity.occurredAt)} · '
                          '${activity.minutes} min',
                        ),
                        trailing: activity.xp > 0
                            ? Text(
                                '+${activity.xp} XP',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
          ],
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Badges',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/achievements'),
                child: const Text('Tout voir'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: badges.take(6).map((badge) {
              return Chip(
                avatar: Icon(
                  badge.unlocked ? badge.icon : Icons.lock_outline,
                  color: badge.unlocked ? Colors.amber.shade800 : null,
                ),
                label: Text(badge.name),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(
      7,
      (index) => DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: 6 - index)),
    );
    final maxMinutes = days
        .map(state.minutesForDate)
        .fold<int>(state.dailyGoalMinutes, (a, b) => a > b ? a : b);
    const labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return Card(
      child: SizedBox(
        height: 190,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: days.map((day) {
              final minutes = state.minutesForDate(day);
              final ratio = maxMinutes == 0 ? 0.0 : minutes / maxMinutes;
              return Expanded(
                child: Semantics(
                  label:
                      '${labels[day.weekday - 1]}, $minutes minutes d’apprentissage',
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '$minutes',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 5),
                      AnimatedContainer(
                        duration: state.animationsEnabled
                            ? const Duration(milliseconds: 450)
                            : Duration.zero,
                        height: 12 + (ratio * 100),
                        width: 22,
                        decoration: BoxDecoration(
                          color: minutes >= state.dailyGoalMinutes
                              ? Colors.green
                              : Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(labels[day.weekday - 1]),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

IconData _iconForActivity(String type) => switch (type) {
  'lesson' => Icons.school_outlined,
  'exercise' => Icons.code,
  'quiz' => Icons.quiz_outlined,
  'project' || 'projectStep' => Icons.rocket_launch_outlined,
  'dailyGoal' => Icons.flag_outlined,
  _ => Icons.bolt,
};

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')} '
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badges = _badges(ref.watch(appStateProvider));
    return ContentLayout(
      title: 'Badges',
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: badges.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final badge = badges[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                child: Icon(badge.unlocked ? badge.icon : Icons.lock_outline),
              ),
              title: Text(
                badge.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(badge.description),
              trailing: badge.unlocked
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 5),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}

List<_Badge> _badges(AppState state) => [
  _Badge(
    'Première leçon',
    'Terminer une première leçon.',
    Icons.school,
    state.completedLessonIds.isNotEmpty,
  ),
  _Badge(
    'Premier exercice',
    'Réussir un premier exercice.',
    Icons.code,
    state.completedExerciseIds.isNotEmpty,
  ),
  _Badge(
    'Premier quiz',
    'Terminer un quiz.',
    Icons.quiz,
    state.quizScores.isNotEmpty,
  ),
  _Badge(
    'Sans faute',
    'Obtenir 100 % à un quiz.',
    Icons.stars,
    state.quizScores.values.any((score) => score == 100),
  ),
  _Badge(
    'Série de 3 jours',
    'Apprendre trois jours de suite.',
    Icons.local_fire_department,
    state.streakDays >= 3,
  ),
  _Badge(
    'Série de 7 jours',
    'Apprendre sept jours de suite.',
    Icons.whatshot,
    state.streakDays >= 7,
  ),
  _Badge(
    'Série de 30 jours',
    'Apprendre trente jours de suite.',
    Icons.local_fire_department,
    state.streakDays >= 30,
  ),
  _Badge(
    'Maître TypeScript',
    'Terminer au moins dix leçons TypeScript.',
    Icons.data_object,
    state.completedLessonIds.where((id) => id.startsWith('ts-')).length >= 10 ||
        state.completedLessonIds
                .where((id) => id.startsWith('typescript-'))
                .length >=
            10,
  ),
  _Badge(
    'Expert composants',
    'Terminer dix leçons sur les composants.',
    Icons.widgets_outlined,
    state.completedLessonIds
            .where(
              (id) => id.startsWith('cmp-') || id.startsWith('components-'),
            )
            .length >=
        10,
  ),
  _Badge(
    'Expert RxJS',
    'Terminer dix leçons HTTP et RxJS.',
    Icons.stream,
    state.completedLessonIds
            .where((id) => id.startsWith('http') || id.startsWith('rxjs'))
            .length >=
        10,
  ),
  _Badge(
    'Premier projet',
    'Terminer un projet.',
    Icons.rocket_launch,
    state.completedProjectIds.isNotEmpty,
  ),
  _Badge(
    'Projet final terminé',
    'Terminer JobTracker Angular.',
    Icons.emoji_events,
    state.completedProjectIds.contains('jobtracker'),
  ),
  _Badge(
    '1 000 XP',
    'Atteindre mille points.',
    Icons.bolt,
    state.totalXp >= 1000,
  ),
  _Badge(
    '5 000 XP',
    'Atteindre cinq mille points.',
    Icons.bolt,
    state.totalXp >= 5000,
  ),
  _Badge(
    'Angular Master',
    'Terminer l’intégralité du parcours.',
    Icons.workspace_premium,
    state.completedLessonIds.length >= 120,
  ),
];

class _Badge {
  const _Badge(this.name, this.description, this.icon, this.unlocked);

  final String name;
  final String description;
  final IconData icon;
  final bool unlocked;
}

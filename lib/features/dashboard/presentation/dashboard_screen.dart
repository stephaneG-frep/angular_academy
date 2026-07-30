import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/content_layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learning/data/learning_repository.dart';
import '../../progress/data/app_state_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final progress = ref.watch(appStateProvider);
    final catalog = ref.watch(catalogProvider);
    return ContentLayout(
      child: catalog.when(
        loading: () => const LoadingStateWidget(),
        error: (error, stack) => const ErrorStateWidget(
          message:
              'Le contenu local n’a pas pu être chargé. Vérifiez les données de l’application.',
        ),
        data: (data) {
          final todayMinutes = progress.minutesForDate(DateTime.now());
          final totalLessons = data.lessons.length;
          final ratio = totalLessons == 0
              ? 0.0
              : progress.completedLessonIds.length / totalLessons;
          final lastLesson = progress.lastLessonId == null
              ? data.lessons.first
              : data.lessonById(progress.lastLessonId!) ?? data.lessons.first;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.hello,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.readyToProgress,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: strings.globalSearch,
                        onPressed: () => context.push('/search'),
                        icon: const Icon(Icons.search),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: strings.favorites,
                        onPressed: () => context.push('/favorites'),
                        icon: const Icon(Icons.bookmark_outline),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: strings.glossary,
                        onPressed: () => context.push('/glossary'),
                        icon: const Icon(Icons.menu_book_outlined),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverToBoxAdapter(
                  child: _HeroCard(
                    lessonTitle: lastLesson.title,
                    progress: ratio,
                    onContinue: () => context.push('/lessons/${lastLesson.id}'),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: MediaQuery.sizeOf(context).width < 500
                        ? 240
                        : 320,
                    mainAxisExtent: 132,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildListDelegate([
                    _MetricCard(
                      icon: Icons.bolt_rounded,
                      value: '${progress.totalXp}',
                      label: strings.pointsXp,
                      color: Colors.orange,
                    ),
                    _MetricCard(
                      icon: Icons.local_fire_department_rounded,
                      value: '${progress.streakDays} jour',
                      label: strings.currentStreak,
                      color: Colors.deepOrange,
                    ),
                    _MetricCard(
                      icon: Icons.workspace_premium_rounded,
                      value: strings.level(progress.currentLevel),
                      label: progress.initialLevel,
                      color: Colors.purple,
                    ),
                    _MetricCard(
                      icon: Icons.check_circle_rounded,
                      value:
                          '${progress.completedLessonIds.length}/$totalLessons',
                      label: strings.lessonsCompleted,
                      color: Colors.green,
                    ),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    strings.dailyGoal,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 58,
                            height: 58,
                            child: CircularProgressIndicator(
                              value: (todayMinutes / progress.dailyGoalMinutes)
                                  .clamp(0, 1),
                              strokeWidth: 7,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.minutesGoal(
                                    todayMinutes,
                                    progress.dailyGoalMinutes,
                                  ),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Une petite session régulière vaut mieux qu’un long sprint.',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (progress.activityHistory.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.recentActivity,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/progress'),
                          child: Text(strings.seeAll),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverList.separated(
                    itemCount: progress.activityHistory.take(3).length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final activity = progress.activityHistory[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(_activityIcon(activity.type)),
                          ),
                          title: Text(activity.title),
                          subtitle: Text(
                            '${activity.minutes} min'
                            '${activity.xp > 0 ? ' · +${activity.xp} XP' : ''}',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

IconData _activityIcon(String type) => switch (type) {
  'lesson' => Icons.school_outlined,
  'exercise' => Icons.code,
  'quiz' => Icons.quiz_outlined,
  'project' || 'projectStep' => Icons.rocket_launch_outlined,
  'dailyGoal' => Icons.flag_outlined,
  _ => Icons.bolt,
};

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.lessonTitle,
    required this.progress,
    required this.onContinue,
  });

  final String lessonTitle;
  final double progress;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB71C1C), Color(0xFF6A1B9A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).continuePath,
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            lessonTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            color: Colors.white,
            backgroundColor: Colors.white24,
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).round()} % du parcours',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onContinue,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFB71C1C),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(AppLocalizations.of(context).continueLabel),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const Spacer(),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

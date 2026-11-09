import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/courses/presentation/course_detail_screen.dart';
import '../features/courses/presentation/courses_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/exercises/presentation/exercise_screen.dart';
import '../features/exercises/presentation/exercises_screen.dart';
import '../features/favorites/presentation/favorites_screen.dart';
import '../features/glossary/presentation/glossary_screen.dart';
import '../features/lessons/presentation/lesson_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/progress/data/app_state_controller.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/projects/presentation/project_detail_screen.dart';
import '../features/projects/presentation/projects_screen.dart';
import '../features/quizzes/presentation/quiz_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/search/presentation/search_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingComplete = ref.watch(
    appStateProvider.select((state) => state.onboardingComplete),
  );
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    // Toujours démarrer sur l'accueil : rouvrir directement une leçon la
    // laissait sans page en dessous (pas de navigation, retour = quitter).
    // La carte « Continuer le parcours » reprend la dernière leçon.
    initialLocation: onboardingComplete ? '/dashboard' : '/onboarding',
    redirect: (context, state) {
      final onboarding = state.matchedLocation == '/onboarding';
      if (!onboardingComplete && !onboarding) return '/onboarding';
      if (onboardingComplete && onboarding) return '/dashboard';
      return null;
    },
    errorBuilder: (context, state) => const _NotFoundScreen(),
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/dashboard'),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/courses',
                builder: (context, state) => const CoursesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/exercises',
                builder: (context, state) => const ExercisesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/projects',
                builder: (context, state) => const ProjectsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/courses/:courseId',
        builder: (context, state) =>
            CourseDetailScreen(moduleId: state.pathParameters['courseId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/lessons/:lessonId',
        builder: (context, state) =>
            LessonScreen(lessonId: state.pathParameters['lessonId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/exercises/:exerciseId',
        builder: (context, state) =>
            ExerciseScreen(exerciseId: state.pathParameters['exerciseId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/quizzes/:quizId',
        builder: (context, state) =>
            QuizScreen(moduleId: state.pathParameters['quizId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/projects/:projectId',
        builder: (context, state) =>
            ProjectDetailScreen(projectId: state.pathParameters['projectId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/achievements',
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/glossary',
        builder: (context, state) => const GlossaryScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
    ],
  );
  // Le routeur est recréé quand l'onboarding change d'état : on libère
  // l'instance précédente.
  ref.onDispose(router.dispose);
  return router;
});

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off_outlined, size: 72),
              const SizedBox(height: 18),
              Text(
                'Page introuvable',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Cette adresse ne correspond à aucun contenu local.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Retour à l’accueil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

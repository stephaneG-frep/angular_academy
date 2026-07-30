// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Angular Academy';

  @override
  String get home => 'Home';

  @override
  String get learningPath => 'Learning path';

  @override
  String get practice => 'Practice';

  @override
  String get projects => 'Projects';

  @override
  String get progress => 'Progress';

  @override
  String get progressShort => 'Progress';

  @override
  String get settings => 'Settings';

  @override
  String get settingsShort => 'Options';

  @override
  String get hello => 'Hello 👋';

  @override
  String get readyToProgress => 'Ready to make progress?';

  @override
  String get continuePath => 'CONTINUE YOUR PATH';

  @override
  String get continueLabel => 'Continue';

  @override
  String get pointsXp => 'XP points';

  @override
  String get currentStreak => 'current streak';

  @override
  String level(int level) {
    return 'Level $level';
  }

  @override
  String get lessonsCompleted => 'lessons completed';

  @override
  String get dailyGoal => 'Today\'s goal';

  @override
  String minutesGoal(int current, int goal) {
    return '$current / $goal minutes';
  }

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get seeAll => 'See all';

  @override
  String get favorites => 'Favorites';

  @override
  String get glossary => 'Glossary';

  @override
  String get globalSearch => 'Global search';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get automatic => 'Auto';

  @override
  String get learning => 'Learning';

  @override
  String get language => 'Interface language';

  @override
  String get dailyReminder => 'Learning reminder';

  @override
  String get dailyReminderDescription =>
      'Local notification, even while offline';

  @override
  String get exportProgress => 'Export progress';

  @override
  String get importProgress => 'Import progress';

  @override
  String get about => 'About';

  @override
  String get welcomeTitle => 'Welcome to Angular Academy';

  @override
  String get welcomeDescription =>
      'Learn Angular at your own pace, even while offline.';

  @override
  String get progressivePath => 'A progressive learning path';

  @override
  String get progressivePathDescription =>
      'Eight modules guide you from Web and TypeScript fundamentals to advanced Angular.';

  @override
  String get practiceTitle => 'Learn by doing';

  @override
  String get practiceDescription =>
      'Exercises, quizzes and projects turn each concept into a practical skill.';

  @override
  String get startingPoint => 'Your starting point';

  @override
  String get startingPointDescription =>
      'Choose your current experience to personalize the learning path.';

  @override
  String get continueOnboarding => 'Continue';

  @override
  String get skip => 'Skip';

  @override
  String get startLearning => 'Start learning';
}

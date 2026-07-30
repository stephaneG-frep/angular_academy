// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Angular Academy';

  @override
  String get home => 'Accueil';

  @override
  String get learningPath => 'Parcours';

  @override
  String get practice => 'Pratique';

  @override
  String get projects => 'Projets';

  @override
  String get progress => 'Progression';

  @override
  String get progressShort => 'Progrès';

  @override
  String get settings => 'Réglages';

  @override
  String get settingsShort => 'Options';

  @override
  String get hello => 'Bonjour 👋';

  @override
  String get readyToProgress => 'Prêt à progresser ?';

  @override
  String get continuePath => 'CONTINUER LE PARCOURS';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get pointsXp => 'points XP';

  @override
  String get currentStreak => 'série actuelle';

  @override
  String level(int level) {
    return 'Niveau $level';
  }

  @override
  String get lessonsCompleted => 'leçons terminées';

  @override
  String get dailyGoal => 'Votre objectif du jour';

  @override
  String minutesGoal(int current, int goal) {
    return '$current / $goal minutes';
  }

  @override
  String get recentActivity => 'Activité récente';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get favorites => 'Favoris';

  @override
  String get glossary => 'Glossaire';

  @override
  String get globalSearch => 'Recherche globale';

  @override
  String get appearance => 'Apparence';

  @override
  String get theme => 'Thème';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get automatic => 'Auto';

  @override
  String get learning => 'Apprentissage';

  @override
  String get language => 'Langue de l’interface';

  @override
  String get dailyReminder => 'Rappel d’apprentissage';

  @override
  String get dailyReminderDescription =>
      'Notification locale, même sans connexion';

  @override
  String get exportProgress => 'Exporter la progression';

  @override
  String get importProgress => 'Importer la progression';

  @override
  String get about => 'À propos';

  @override
  String get welcomeTitle => 'Bienvenue dans Angular Academy';

  @override
  String get welcomeDescription =>
      'Apprenez Angular en français, à votre rythme et même hors connexion.';

  @override
  String get progressivePath => 'Un parcours progressif';

  @override
  String get progressivePathDescription =>
      'Huit modules vous guident du Web et de TypeScript jusqu’à Angular avancé.';

  @override
  String get practiceTitle => 'Apprendre en pratiquant';

  @override
  String get practiceDescription =>
      'Exercices, quiz et projets transforment chaque notion en compétence.';

  @override
  String get startingPoint => 'Votre point de départ';

  @override
  String get startingPointDescription =>
      'Choisissez votre expérience actuelle pour personnaliser le parcours.';

  @override
  String get continueOnboarding => 'Continuer';

  @override
  String get skip => 'Passer';

  @override
  String get startLearning => 'Commencer mon apprentissage';
}

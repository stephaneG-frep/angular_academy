import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Angular Academy'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get home;

  /// No description provided for @learningPath.
  ///
  /// In fr, this message translates to:
  /// **'Parcours'**
  String get learningPath;

  /// No description provided for @practice.
  ///
  /// In fr, this message translates to:
  /// **'Pratique'**
  String get practice;

  /// No description provided for @projects.
  ///
  /// In fr, this message translates to:
  /// **'Projets'**
  String get projects;

  /// No description provided for @progress.
  ///
  /// In fr, this message translates to:
  /// **'Progression'**
  String get progress;

  /// No description provided for @progressShort.
  ///
  /// In fr, this message translates to:
  /// **'Progrès'**
  String get progressShort;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settings;

  /// No description provided for @settingsShort.
  ///
  /// In fr, this message translates to:
  /// **'Options'**
  String get settingsShort;

  /// No description provided for @hello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour 👋'**
  String get hello;

  /// No description provided for @readyToProgress.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à progresser ?'**
  String get readyToProgress;

  /// No description provided for @continuePath.
  ///
  /// In fr, this message translates to:
  /// **'CONTINUER LE PARCOURS'**
  String get continuePath;

  /// No description provided for @continueLabel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueLabel;

  /// No description provided for @pointsXp.
  ///
  /// In fr, this message translates to:
  /// **'points XP'**
  String get pointsXp;

  /// No description provided for @currentStreak.
  ///
  /// In fr, this message translates to:
  /// **'série actuelle'**
  String get currentStreak;

  /// No description provided for @level.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level}'**
  String level(int level);

  /// No description provided for @lessonsCompleted.
  ///
  /// In fr, this message translates to:
  /// **'leçons terminées'**
  String get lessonsCompleted;

  /// No description provided for @dailyGoal.
  ///
  /// In fr, this message translates to:
  /// **'Votre objectif du jour'**
  String get dailyGoal;

  /// No description provided for @minutesGoal.
  ///
  /// In fr, this message translates to:
  /// **'{current} / {goal} minutes'**
  String minutesGoal(int current, int goal);

  /// No description provided for @recentActivity.
  ///
  /// In fr, this message translates to:
  /// **'Activité récente'**
  String get recentActivity;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get seeAll;

  /// No description provided for @favorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get favorites;

  /// No description provided for @glossary.
  ///
  /// In fr, this message translates to:
  /// **'Glossaire'**
  String get glossary;

  /// No description provided for @globalSearch.
  ///
  /// In fr, this message translates to:
  /// **'Recherche globale'**
  String get globalSearch;

  /// No description provided for @appearance.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get dark;

  /// No description provided for @automatic.
  ///
  /// In fr, this message translates to:
  /// **'Auto'**
  String get automatic;

  /// No description provided for @learning.
  ///
  /// In fr, this message translates to:
  /// **'Apprentissage'**
  String get learning;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l’interface'**
  String get language;

  /// No description provided for @dailyReminder.
  ///
  /// In fr, this message translates to:
  /// **'Rappel d’apprentissage'**
  String get dailyReminder;

  /// No description provided for @dailyReminderDescription.
  ///
  /// In fr, this message translates to:
  /// **'Notification locale, même sans connexion'**
  String get dailyReminderDescription;

  /// No description provided for @exportProgress.
  ///
  /// In fr, this message translates to:
  /// **'Exporter la progression'**
  String get exportProgress;

  /// No description provided for @importProgress.
  ///
  /// In fr, this message translates to:
  /// **'Importer la progression'**
  String get importProgress;

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue dans Angular Academy'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Apprenez Angular en français, à votre rythme et même hors connexion.'**
  String get welcomeDescription;

  /// No description provided for @progressivePath.
  ///
  /// In fr, this message translates to:
  /// **'Un parcours progressif'**
  String get progressivePath;

  /// No description provided for @progressivePathDescription.
  ///
  /// In fr, this message translates to:
  /// **'Huit modules vous guident du Web et de TypeScript jusqu’à Angular avancé.'**
  String get progressivePathDescription;

  /// No description provided for @practiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Apprendre en pratiquant'**
  String get practiceTitle;

  /// No description provided for @practiceDescription.
  ///
  /// In fr, this message translates to:
  /// **'Exercices, quiz et projets transforment chaque notion en compétence.'**
  String get practiceDescription;

  /// No description provided for @startingPoint.
  ///
  /// In fr, this message translates to:
  /// **'Votre point de départ'**
  String get startingPoint;

  /// No description provided for @startingPointDescription.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre expérience actuelle pour personnaliser le parcours.'**
  String get startingPointDescription;

  /// No description provided for @continueOnboarding.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueOnboarding;

  /// No description provided for @skip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get skip;

  /// No description provided for @startLearning.
  ///
  /// In fr, this message translates to:
  /// **'Commencer mon apprentissage'**
  String get startLearning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

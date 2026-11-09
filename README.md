# Angular Academy

Application Flutter Material 3, hors connexion, pour apprendre Angular en
français du niveau débutant au niveau avancé.

## Fonctionnalités de la V2

- onboarding en quatre étapes avec niveau initial ;
- parcours complet de huit modules et plus de 120 leçons ;
- blocs de code colorés, copiables et repliables ;
- 44 exercices et sept formats interactifs avec validation souple ;
- huit quiz aléatoires de cinq questions ;
- huit mini-projets détaillés, checklists persistantes et JobTracker Angular ;
- progression quotidienne, XP, niveaux, 15 badges et reprise exacte ;
- statistiques sur sept jours et historique d’activité ;
- recherche globale avec filtres, historique et surlignage ;
- glossaire de 30 notions ;
- stockage local Hive CE et import/export JSON ;
- rappels locaux hebdomadaires configurables sur Android ;
- interface française et anglaise avec taille de texte réglable ;
- identité visuelle, icône et écran de lancement personnalisés ;
- interface responsive mobile, tablette, Linux et Web ;
- thèmes clair, sombre et système.

## Architecture

Le code est organisé par fonctionnalités dans `lib/features`. Les contenus
pédagogiques sont séparés des widgets dans `assets/data`. Riverpod porte l’état,
GoRouter la navigation et Hive CE la persistance.

## Lancer le projet

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Pour le Web :

```bash
flutter run -d chrome
```

Pour Linux :

```bash
flutter run -d linux
```

## Publier sur Android

La version release est signée avec la clé décrite dans `android/key.properties`.
Ce fichier et le keystore ne doivent jamais être versionnés (ils sont ignorés
par `android/.gitignore`). Sans ce fichier, la release est signée avec la clé
de debug : pratique en local, mais refusée par le Play Store.

1. Créer le keystore une seule fois et le conserver précieusement :

   ```bash
   keytool -genkey -v -keystore ~/angular-academy-upload.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Créer `android/key.properties` :

   ```properties
   storePassword=<mot de passe du keystore>
   keyPassword=<mot de passe de la clé>
   keyAlias=upload
   storeFile=/chemin/absolu/vers/angular-academy-upload.jks
   ```

3. Construire le paquet : `flutter build appbundle`.


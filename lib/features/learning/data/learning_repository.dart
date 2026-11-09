import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/learning_models.dart';

final learningRepositoryProvider = Provider<LearningRepository>(
  (ref) => const LearningRepository(),
);

final catalogProvider = FutureProvider<LearningCatalog>(
  (ref) => ref.watch(learningRepositoryProvider).load(),
);

class LearningCatalog {
  const LearningCatalog({
    required this.modules,
    required this.exercises,
    required this.quizzes,
    required this.projects,
    required this.glossary,
  });

  final List<CourseModule> modules;
  final List<Exercise> exercises;
  final Map<String, List<QuizQuestion>> quizzes;
  final List<LearningProject> projects;
  final List<GlossaryTerm> glossary;

  List<Lesson> get lessons =>
      modules.expand((module) => module.lessons).toList(growable: false);

  CourseModule? moduleById(String id) =>
      modules.where((module) => module.id == id).firstOrNull;

  Lesson? lessonById(String id) =>
      lessons.where((lesson) => lesson.id == id).firstOrNull;

  Exercise? exerciseById(String id) =>
      exercises.where((exercise) => exercise.id == id).firstOrNull;
}

class LearningRepository {
  const LearningRepository();

  Future<LearningCatalog> load() async {
    try {
      final results = await Future.wait([
        rootBundle.loadString('assets/data/modules.json'),
        rootBundle.loadString('assets/data/exercises.json'),
        rootBundle.loadString('assets/data/quizzes.json'),
        rootBundle.loadString('assets/data/projects.json'),
        rootBundle.loadString('assets/data/glossary.json'),
        rootBundle.loadString('assets/data/syllabus.json'),
      ]);
      final modulesJson = jsonDecode(results[0]) as List<dynamic>;
      final exercisesJson = jsonDecode(results[1]) as List<dynamic>;
      final quizzesJson = jsonDecode(results[2]) as Map<String, dynamic>;
      final projectsJson = jsonDecode(results[3]) as List<dynamic>;
      final glossaryJson = jsonDecode(results[4]) as List<dynamic>;
      final syllabusJson = jsonDecode(results[5]) as Map<String, dynamic>;

      final modules = modulesJson
          .map((item) => CourseModule.fromJson(item as Map<String, dynamic>))
          .toList();

      return LearningCatalog(
        modules: _expandSyllabus(modules, syllabusJson),
        exercises: exercisesJson
            .map((item) => Exercise.fromJson(item as Map<String, dynamic>))
            .toList(),
        quizzes: quizzesJson.map(
          (key, value) => MapEntry(
            key,
            (value as List<dynamic>)
                .map(
                  (item) => QuizQuestion.fromJson(item as Map<String, dynamic>),
                )
                .toList(),
          ),
        ),
        projects: projectsJson
            .map(
              (item) => LearningProject.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
        glossary: glossaryJson
            .map((item) => GlossaryTerm.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on Object catch (error) {
      throw FormatException(
        'Impossible de charger les contenus pédagogiques locaux.',
        error,
      );
    }
  }

  List<CourseModule> _expandSyllabus(
    List<CourseModule> modules,
    Map<String, dynamic> syllabus,
  ) {
    return modules.map((module) {
      final entries = (syllabus[module.id] as List? ?? []).map(
        (item) => SyllabusEntry.fromJson(item as Map<String, dynamic>),
      );
      final existingIds = module.lessons.map((lesson) => lesson.id).toSet();
      final lessons = [...module.lessons];
      for (final entry in entries) {
        // Les leçons rédigées à la main portent le même identifiant que leur
        // entrée de syllabus : elles ne sont jamais générées en double.
        if (!existingIds.add(entry.id)) continue;
        lessons.add(
          _buildSyllabusLesson(
            module: module,
            id: entry.id,
            title: entry.title,
            order: lessons.length + 1,
          ),
        );
      }
      lessons.sort((a, b) => a.order.compareTo(b.order));
      return CourseModule(
        id: module.id,
        title: module.title,
        description: module.description,
        icon: module.icon,
        color: module.color,
        order: module.order,
        lessons: lessons,
      );
    }).toList();
  }

  Lesson _buildSyllabusLesson({
    required CourseModule module,
    required String id,
    required String title,
    required int order,
  }) {
    final topic = title.toLowerCase();
    final example = _exampleFor(topic, module.id);
    return Lesson(
      id: id,
      moduleId: module.id,
      title: title,
      description:
          'Comprendre $title et l’appliquer dans une application réaliste.',
      objective:
          'À la fin de cette leçon, vous saurez expliquer $title, reconnaître '
          'son rôle et l’utiliser dans un cas concret.',
      content:
          '$title s’inscrit dans le module « ${module.title} ». Commencez par '
          'identifier le problème résolu, puis observez la syntaxe dans '
          'l’exemple. Reproduisez-le avec une petite variation et vérifiez le '
          'résultat. Dans un projet professionnel, gardez une responsabilité '
          'claire, des noms explicites et traitez les états d’erreur dès la '
          'conception.',
      estimatedMinutes: module.order <= 3 ? 14 : 20,
      difficulty: module.order <= 3
          ? 'Débutant'
          : module.order <= 6
          ? 'Intermédiaire'
          : 'Avancé',
      codeExamples: [
        CodeExample(
          language: example.$1,
          title: 'Exemple · $title',
          code: example.$2,
        ),
      ],
      keyPoints: [
        '$title répond à un besoin précis : identifiez-le avant de coder.',
        'Préférez une implémentation lisible, typée et facile à tester.',
        'Validez le comportement nominal, le cas vide et le cas d’erreur.',
      ],
      commonMistakes: [
        'Copier la syntaxe sans comprendre le flux de données.',
        'Mélanger cette responsabilité avec de la logique sans rapport.',
      ],
      order: order,
    );
  }

  (String, String) _exampleFor(String topic, String moduleId) {
    if (topic.contains('dom et')) {
      return (
        'javascript',
        "const button = document.querySelector('button');\nbutton?.addEventListener('click', event => {\n  console.log(event.currentTarget);\n});",
      );
    }
    if (topic.contains('fetch api')) {
      return (
        'javascript',
        "const response = await fetch('/api/courses');\nif (!response.ok) throw new Error(`HTTP \${response.status}`);\nconst courses = await response.json();",
      );
    }
    if (topic.contains('stockage navigateur')) {
      return (
        'javascript',
        "localStorage.setItem('settings', JSON.stringify(settings));\nconst saved = JSON.parse(localStorage.getItem('settings') ?? '{}');",
      );
    }
    if (topic.contains('accessibilité web')) {
      return (
        'html',
        '<label for="email">Adresse e-mail</label>\n<input id="email" type="email" autocomplete="email">\n<button type="submit">S’inscrire</button>',
      );
    }
    if (topic.contains('npm')) {
      return (
        'json',
        '"scripts": {\n  "start": "ng serve",\n  "test": "ng test --watch=false",\n  "build": "ng build"\n}',
      );
    }
    if (topic.contains('narrowing')) {
      return (
        'typescript',
        "function label(value: string | number) {\n  return typeof value === 'string' ? value.trim() : value.toFixed(0);\n}",
      );
    }
    if (topic.contains('types utilitaires')) {
      return (
        'typescript',
        'type CourseDraft = Partial<Course>;\ntype CourseCard = Pick<Course, \'id\' | \'title\'>;\ntype PublicUser = Omit<User, \'password\'>;',
      );
    }
    if (topic.contains('keyof')) {
      return (
        'typescript',
        'function read<T, K extends keyof T>(item: T, key: K): T[K] {\n  return item[key];\n}',
      );
    }
    if (topic.contains('satisfies')) {
      return (
        'typescript',
        "const routes = { home: '/', courses: '/courses' } satisfies Record<string, `/\${string}`>;",
      );
    }
    if (topic.contains('tsconfig')) {
      return (
        'json',
        '"compilerOptions": {\n  "strict": true,\n  "noUncheckedIndexedAccess": true,\n  "noImplicitOverride": true\n}',
      );
    }
    if (topic.contains('références de template')) {
      return (
        'html',
        '<input #query type="search">\n<button (click)="search(query.value)">Rechercher</button>',
      );
    }
    if (topic.contains('encapsulation')) {
      return (
        'typescript',
        "@Component({\n  selector: 'app-card',\n  templateUrl: './card.html',\n  styleUrl: './card.scss',\n  encapsulation: ViewEncapsulation.Emulated\n})",
      );
    }
    if (topic.contains('classes et styles')) {
      return (
        'html',
        '<article [class.selected]="selected()" [style.opacity]="disabled() ? 0.5 : 1">\n  {{ title() }}\n</article>',
      );
    }
    if (topic.contains('devtools')) {
      return (
        'text',
        '1. Ouvrir Angular DevTools\n2. Inspecter l’arbre des composants\n3. Profiler une interaction\n4. Comparer les cycles mesurés',
      );
    }
    if (topic.contains('@defer')) {
      return (
        'html',
        '@defer (on viewport) {\n  <app-heavy-chart />\n} @placeholder {\n  <app-chart-skeleton />\n}',
      );
    }
    if (topic.contains('signal inputs')) {
      return (
        'typescript',
        'course = input.required<Course>();\nselected = output<string>();\nselect() { this.selected.emit(this.course().id); }',
      );
    }
    if (topic.contains('avec model')) {
      return (
        'typescript',
        'value = model(0);\nincrement() { this.value.update(current => current + 1); }\n// Parent : <app-counter [(value)]="count" />',
      );
    }
    if (topic.contains('host binding')) {
      return (
        'typescript',
        "@Component({\n  host: { '[class.active]': 'active()', '(keydown.enter)': 'select()' }\n})",
      );
    }
    if (topic.contains('composants dynamiques')) {
      return (
        'typescript',
        'const ref = this.container.createComponent(AlertComponent);\nref.setInput(\'message\', \'Cours terminé\');\nref.instance.closed.subscribe(() => ref.destroy());',
      );
    }
    if (topic.contains('contentchild')) {
      return (
        'typescript',
        'header = contentChild.required(CardHeader);\nheaders = contentChildren(CardHeader);\n// Les requêtes lisent le contenu projeté par le parent.',
      );
    }
    if (topic.contains('injectiontoken')) {
      return (
        'typescript',
        "export const API_CONFIG = new InjectionToken<ApiConfig>('api.config');\nproviders: [{ provide: API_CONFIG, useValue: environment.api }]",
      );
    }
    if (topic.contains('hiérarchie des injecteurs')) {
      return (
        'typescript',
        "export const routes: Routes = [{\n  path: 'admin',\n  providers: [AdminStore],\n  loadChildren: () => import('./admin/routes')\n}];",
      );
    }
    if (topic.contains('effects')) {
      return (
        'typescript',
        "effect(() => {\n  localStorage.setItem('theme', this.theme());\n});\nsummary = computed(() => `\${this.items().length} éléments`);",
      );
    }
    if (topic.contains('façades')) {
      return (
        'typescript',
        'export class CoursesFacade {\n  private api = inject(CoursesApi);\n  readonly courses = toSignal(this.api.load(), { initialValue: [] });\n}',
      );
    }
    if (topic.contains('centralisée des erreurs')) {
      return (
        'typescript',
        "return next(req).pipe(catchError(error => {\n  this.notifications.error('Action impossible');\n  return throwError(() => error);\n}));",
      );
    }
    if (topic.contains('validation croisée')) {
      return (
        'typescript',
        'const passwordsMatch: ValidatorFn = group =>\n  group.value.password === group.value.confirmPassword\n    ? null : { passwordMismatch: true };',
      );
    }
    if (topic.contains('resolver')) {
      return (
        'typescript',
        'export const courseResolver: ResolveFn<Course> = route =>\n  inject(CoursesApi).get(route.paramMap.get(\'id\')!);',
      );
    }
    if (topic.contains('métadonnées de navigation')) {
      return (
        'typescript',
        "{ path: 'courses/:id', title: courseTitleResolver, component: CoursePage }",
      );
    }
    if (topic.contains('catcherror')) {
      return (
        'typescript',
        'return this.api.load().pipe(\n  retry({ count: 2, delay: 500 }),\n  catchError(() => of([])),\n  finalize(() => this.loading.set(false))\n);',
      );
    }
    if (topic.contains('combinelatest')) {
      return (
        'typescript',
        'vm\$ = combineLatest([this.courses\$, this.filter\$]).pipe(\n  map(([courses, filter]) => courses.filter(course => course.level === filter))\n);',
      );
    }
    if (topic.contains('concatmap')) {
      return (
        'typescript',
        '// Recherche : switchMap\n// Sauvegardes ordonnées : concatMap\n// Parallèle : mergeMap\n// Anti-double-clic : exhaustMap',
      );
    }
    if (topic.contains('sharereplay')) {
      return (
        'typescript',
        'courses\$ = this.http.get<Course[]>(\'/api/courses\').pipe(\n  shareReplay({ bufferSize: 1, refCount: true })\n);',
      );
    }
    if (topic.contains('takeuntildestroyed')) {
      return (
        'typescript',
        'private destroyRef = inject(DestroyRef);\nthis.source\$.pipe(\n  takeUntilDestroyed(this.destroyRef)\n).subscribe();',
      );
    }
    if (topic.contains('ssr') || topic.contains('hydratation')) {
      return (
        'typescript',
        'export const appConfig: ApplicationConfig = {\n  providers: [provideClientHydration(withEventReplay())]\n};',
      );
    }
    if (topic.contains('zone.js')) {
      return (
        'typescript',
        'bootstrapApplication(AppComponent, {\n  providers: [provideZonelessChangeDetection()]\n});',
      );
    }
    if (topic.contains('pwa')) {
      return (
        'bash',
        'ng add @angular/pwa\nng build\n# Tester manifest et cache hors connexion sur un serveur HTTPS',
      );
    }
    if (topic.contains('internationalisation')) {
      return (
        'html',
        '<h1 i18n="Titre de bienvenue|Accueil principal">Bienvenue</h1>\n<p i18n>Vous avez terminé {{ count }} leçons.</p>',
      );
    }
    if (topic.contains('ci cd')) {
      return (
        'bash',
        'npm ci\nnpm run lint\nnpm test -- --watch=false\nnpm run build\n# Publier uniquement après succès des contrôles',
      );
    }
    if (topic.contains('html')) {
      return (
        'html',
        '<main>\n  <h1>Angular Academy</h1>\n  <p>Un contenu sémantique.</p>\n</main>',
      );
    }
    if (topic.contains('css') || topic.contains('responsive')) {
      return (
        'css',
        '.card {\n  display: grid;\n  gap: 1rem;\n  padding: 1rem;\n}\n@media (min-width: 48rem) {\n  .card { grid-template-columns: 1fr 1fr; }\n}',
      );
    }
    if (topic.contains('variable') || topic.contains('type primitif')) {
      return (
        'typescript',
        "const courseTitle: string = 'Angular';\nlet completedLessons = 0;",
      );
    }
    if (topic.contains('condition')) {
      return (
        'javascript',
        "const message = score >= 70\n  ? 'Module validé'\n  : 'Continuez à pratiquer';",
      );
    }
    if (topic.contains('boucle') || topic.contains('tableau')) {
      return (
        'javascript',
        'const titles = courses\n  .filter(course => course.published)\n  .map(course => course.title);',
      );
    }
    if (topic.contains('fonction')) {
      return (
        'typescript',
        'function progress(done: number, total: number): number {\n  return total === 0 ? 0 : done / total;\n}',
      );
    }
    if (topic.contains('asynchrone')) {
      return (
        'javascript',
        "async function loadCourses() {\n  const response = await fetch('/api/courses');\n  if (!response.ok) throw new Error('Chargement impossible');\n  return response.json();\n}",
      );
    }
    if (topic.contains('interface') || topic.contains('type personnalisé')) {
      return (
        'typescript',
        "interface Lesson {\n  id: string;\n  title: string;\n  level: 'beginner' | 'advanced';\n}",
      );
    }
    if (topic.contains('générique')) {
      return (
        'typescript',
        'interface Result<T> {\n  data: T;\n  error?: string;\n}',
      );
    }
    if (topic.contains('interpolation')) {
      return (
        'html',
        '<h1>{{ course.title }}</h1>\n<p>{{ completed }} leçons terminées</p>',
      );
    }
    if (topic.contains('binding') || topic.contains('événement')) {
      return (
        'html',
        '<button [disabled]="loading" (click)="start()">\n  Commencer\n</button>',
      );
    }
    if (topic.contains('pipe')) {
      return (
        'html',
        "<p>{{ publishedAt | date:'longDate' }}</p>\n<p>{{ title | titlecase }}</p>",
      );
    }
    if (topic.contains('signal')) {
      return (
        'typescript',
        'count = signal(0);\ndouble = computed(() => this.count() * 2);\nincrement() { this.count.update(value => value + 1); }',
      );
    }
    if (topic.contains('service') || topic.contains('injection')) {
      return (
        'typescript',
        "@Injectable({ providedIn: 'root' })\nexport class CoursesService {\n  private http = inject(HttpClient);\n}",
      );
    }
    if (topic.contains('route') ||
        topic.contains('router') ||
        topic.contains('navigation')) {
      return (
        'typescript',
        "export const routes: Routes = [\n  { path: '', component: HomePage },\n  { path: 'courses/:id', component: CoursePage },\n  { path: '**', component: NotFoundPage }\n];",
      );
    }
    if (topic.contains('form') || topic.contains('validator')) {
      return (
        'typescript',
        "form = this.fb.nonNullable.group({\n  name: ['', Validators.required],\n  email: ['', Validators.email]\n});",
      );
    }
    if (topic.contains('http') ||
        topic.contains('requête') ||
        topic.contains('api rest')) {
      return (
        'typescript',
        "load(): Observable<Course[]> {\n  return this.http.get<Course[]>('/api/courses').pipe(\n    catchError(() => of([]))\n  );\n}",
      );
    }
    if (topic.contains('observable') ||
        topic.contains('rxjs') ||
        topic.contains('subject')) {
      return (
        'typescript',
        'results\$ = this.query.valueChanges.pipe(\n  debounceTime(300),\n  distinctUntilChanged(),\n  switchMap(query => this.api.search(query))\n);',
      );
    }
    if (topic.contains('test')) {
      return (
        'typescript',
        "it('affiche le titre', () => {\n  fixture.componentRef.setInput('title', 'Angular');\n  fixture.detectChanges();\n  expect(fixture.nativeElement.textContent).toContain('Angular');\n});",
      );
    }
    if (topic.contains('build') || topic.contains('déploiement')) {
      return (
        'bash',
        'ng test\nng build --configuration production\n# Déployer le contenu de dist/',
      );
    }
    if (moduleId == 'web') {
      return (
        'javascript',
        "const course = { title: 'Angular', completed: false };\nconsole.log(course.title);",
      );
    }
    return (
      'typescript',
      "export class LearningExample {\n  readonly title = '$topic';\n  run(): void {\n    console.log(this.title);\n  }\n}",
    );
  }
}

/// Entrée du syllabus : l'identifiant est figé dans le JSON pour que la
/// progression et les favoris survivent à une correction du titre.
class SyllabusEntry {
  const SyllabusEntry({required this.id, required this.title});

  final String id;
  final String title;

  factory SyllabusEntry.fromJson(Map<String, dynamic> json) =>
      SyllabusEntry(id: json['id'] as String, title: json['title'] as String);
}

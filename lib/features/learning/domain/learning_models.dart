import 'dart:math';

class CourseModule {
  const CourseModule({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.order,
    required this.lessons,
  });

  final String id;
  final String title;
  final String description;
  final String icon;
  final int color;
  final int order;
  final List<Lesson> lessons;

  factory CourseModule.fromJson(Map<String, dynamic> json) => CourseModule(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    icon: json['icon'] as String? ?? 'school',
    color:
        0xFF000000 | int.parse(json['color'] as String? ?? 'DD0031', radix: 16),
    order: json['order'] as int,
    lessons: (json['lessons'] as List<dynamic>)
        .map((item) => Lesson.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

class Lesson {
  const Lesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.description,
    required this.objective,
    required this.content,
    required this.estimatedMinutes,
    required this.difficulty,
    required this.codeExamples,
    required this.keyPoints,
    required this.commonMistakes,
    required this.order,
  });

  final String id;
  final String moduleId;
  final String title;
  final String description;
  final String objective;
  final String content;
  final int estimatedMinutes;
  final String difficulty;
  final List<CodeExample> codeExamples;
  final List<String> keyPoints;
  final List<String> commonMistakes;
  final int order;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] as String,
    moduleId: json['moduleId'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    objective: json['objective'] as String,
    content: json['content'] as String,
    estimatedMinutes: json['estimatedMinutes'] as int,
    difficulty: json['difficulty'] as String,
    codeExamples: (json['codeExamples'] as List<dynamic>? ?? [])
        .map((item) => CodeExample.fromJson(item as Map<String, dynamic>))
        .toList(),
    keyPoints: List<String>.from(json['keyPoints'] as List<dynamic>),
    commonMistakes: List<String>.from(json['commonMistakes'] as List<dynamic>),
    order: json['order'] as int,
  );
}

class CodeExample {
  const CodeExample({
    required this.language,
    required this.title,
    required this.code,
  });

  final String language;
  final String title;
  final String code;

  factory CodeExample.fromJson(Map<String, dynamic> json) => CodeExample(
    language: json['language'] as String,
    title: json['title'] as String,
    code: json['code'] as String,
  );
}

enum ExerciseType {
  multipleChoice,
  code,
  trueFalse,
  orderLines,
  findError,
  matching,
  miniChallenge,
}

class Exercise {
  const Exercise({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.prompt,
    required this.type,
    required this.options,
    required this.answers,
    required this.keywords,
    required this.hint,
    required this.explanation,
    required this.matches,
  });

  final String id;
  final String moduleId;
  final String title;
  final String prompt;
  final ExerciseType type;
  final List<String> options;
  final List<String> answers;
  final List<String> keywords;
  final String hint;
  final String explanation;
  final Map<String, String> matches;

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    moduleId: json['moduleId'] as String,
    title: json['title'] as String,
    prompt: json['prompt'] as String,
    type: ExerciseType.values.byName(json['type'] as String),
    options: List<String>.from(json['options'] as List<dynamic>? ?? []),
    answers: List<String>.from(json['answers'] as List<dynamic>),
    keywords: List<String>.from(json['keywords'] as List<dynamic>? ?? []),
    hint: json['hint'] as String,
    explanation: json['explanation'] as String,
    matches: Map<String, String>.from(json['matches'] as Map? ?? {}),
  );
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  /// Copie dont les options sont mélangées et dont [correctIndex] suit la
  /// bonne réponse : sa position dans le JSON ne doit pas être devinable.
  QuizQuestion withShuffledOptions([Random? random]) {
    final order = List<int>.generate(options.length, (index) => index)
      ..shuffle(random);
    return QuizQuestion(
      id: id,
      question: question,
      options: [for (final index in order) options[index]],
      correctIndex: order.indexOf(correctIndex),
      explanation: explanation,
    );
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
    id: json['id'] as String,
    question: json['question'] as String,
    options: List<String>.from(json['options'] as List<dynamic>),
    correctIndex: json['correctIndex'] as int,
    explanation: json['explanation'] as String,
  );
}

class LearningProject {
  const LearningProject({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.minutes,
    required this.xp,
    required this.steps,
    required this.expectedResult,
    required this.prerequisites,
    required this.files,
    required this.hints,
    required this.solution,
  });

  final String id;
  final String title;
  final String description;
  final String difficulty;
  final int minutes;
  final int xp;
  final List<String> steps;
  final String expectedResult;
  final List<String> prerequisites;
  final List<String> files;
  final List<String> hints;
  final String solution;

  factory LearningProject.fromJson(Map<String, dynamic> json) =>
      LearningProject(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        difficulty: json['difficulty'] as String,
        minutes: json['minutes'] as int,
        xp: json['xp'] as int,
        steps: List<String>.from(json['steps'] as List<dynamic>),
        expectedResult:
            json['expectedResult'] as String? ??
            'Une application fonctionnelle, responsive et accessible.',
        prerequisites: List<String>.from(
          json['prerequisites'] as List? ??
              ['TypeScript', 'Composants Angular', 'Templates'],
        ),
        files: List<String>.from(
          json['files'] as List? ??
              ['app.routes.ts', 'features/', 'shared/', 'core/'],
        ),
        hints: List<String>.from(
          json['hints'] as List? ??
              [
                'Commencez par le modèle de données.',
                'Validez chaque étape avant de poursuivre.',
                'Gardez les composants de présentation simples.',
              ],
        ),
        solution:
            json['solution'] as String? ??
            'La solution de référence utilise des composants standalone, des '
                'services injectables, des formulaires typés et une gestion '
                'explicite des états de chargement, succès, vide et erreur.',
      );
}

class GlossaryTerm {
  const GlossaryTerm({
    required this.id,
    required this.term,
    required this.definition,
    required this.example,
  });

  final String id;
  final String term;
  final String definition;
  final String example;

  factory GlossaryTerm.fromJson(Map<String, dynamic> json) => GlossaryTerm(
    id: json['id'] as String,
    term: json['term'] as String,
    definition: json['definition'] as String,
    example: json['example'] as String,
  );
}

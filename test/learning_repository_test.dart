import 'package:angular_academy/features/learning/data/learning_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('charge le catalogue de démonstration complet', (tester) async {
    final catalog = await const LearningRepository().load();

    expect(catalog.modules, hasLength(8));
    expect(catalog.lessons, hasLength(177));
    expect(catalog.exercises, hasLength(68));
    expect(
      catalog.exercises.map((exercise) => exercise.type).toSet().length,
      7,
    );
    expect(catalog.quizzes, hasLength(8));
    expect(catalog.quizzes.values.every((quiz) => quiz.length == 5), isTrue);
    expect(catalog.projects, hasLength(14));
    expect(catalog.glossary, hasLength(30));
    expect(catalog.lessons.map((lesson) => lesson.id).toSet(), hasLength(177));
    expect(
      catalog.exercises.map((exercise) => exercise.id).toSet(),
      hasLength(68),
    );
    expect(
      catalog.projects.map((project) => project.id).toSet(),
      hasLength(14),
    );
  });
}

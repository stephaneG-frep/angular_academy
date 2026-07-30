import 'package:angular_academy/features/learning/data/learning_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('charge le catalogue de démonstration complet', (tester) async {
    final catalog = await const LearningRepository().load();

    expect(catalog.modules, hasLength(8));
    expect(catalog.lessons.length, greaterThanOrEqualTo(120));
    expect(catalog.exercises, hasLength(44));
    expect(
      catalog.exercises.map((exercise) => exercise.type).toSet().length,
      7,
    );
    expect(catalog.quizzes, hasLength(8));
    expect(catalog.quizzes.values.every((quiz) => quiz.length == 5), isTrue);
    expect(catalog.projects, hasLength(8));
    expect(catalog.glossary, hasLength(30));
  });
}

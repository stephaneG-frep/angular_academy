import 'package:angular_academy/features/exercises/exercise_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = ExerciseValidator();

  test('ignore les espaces et la casse', () {
    expect(
      validator.validate(
        input: '  THIS.count ++ ; ',
        acceptedAnswers: const ['this.count++;'],
      ),
      isTrue,
    );
  });

  test('accepte une solution contenant tous les mots-clés', () {
    expect(
      validator.validate(
        input: 'export class Counter { increment() { this.count += 1; } }',
        acceptedAnswers: const ['this.count++;'],
        requiredKeywords: const ['class', 'increment', 'count'],
      ),
      isTrue,
    );
  });

  test('refuse une réponse incomplète', () {
    expect(
      validator.validate(
        input: 'count = 1',
        acceptedAnswers: const ['this.count++;'],
        requiredKeywords: const ['this', 'count', '++'],
      ),
      isFalse,
    );
  });
}

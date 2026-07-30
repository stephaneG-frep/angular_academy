class ExerciseValidator {
  const ExerciseValidator();

  bool validate({
    required String input,
    required List<String> acceptedAnswers,
    List<String> requiredKeywords = const [],
  }) {
    final normalizedInput = normalize(input);
    final exactMatch = acceptedAnswers
        .map(normalize)
        .any((answer) => answer == normalizedInput);
    if (exactMatch) return true;
    if (requiredKeywords.isEmpty) return false;
    return requiredKeywords
        .map(normalize)
        .every((keyword) => normalizedInput.contains(keyword));
  }

  String normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'\s*([{}();=+\[\]])\s*'), r'$1');
}

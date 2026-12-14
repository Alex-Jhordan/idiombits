String normalizeEnglishText(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'[^\w\s]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

bool isAnswerCorrect(String userInput, String expectedEnglish) {
  return normalizeEnglishText(userInput) ==
      normalizeEnglishText(expectedEnglish);
}

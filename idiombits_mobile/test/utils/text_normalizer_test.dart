import 'package:flutter_test/flutter_test.dart';
import 'package:idiombits_mobile/core/utils/text_normalizer.dart';

void main() {
  group('normalizeEnglishText', () {
    test('removes punctuation, folds case, and collapses whitespace', () {
      expect(
        normalizeEnglishText('  The QUICK,\t brown fox!  '),
        'the quick brown fox',
      );
    });

    test('removes apostrophes without expanding contractions', () {
      expect(normalizeEnglishText('  Don’t stop. '), 'dont stop');
    });
  });

  group('isAnswerCorrect', () {
    test('ignores case, punctuation, and repeated whitespace', () {
      expect(
        isAnswerCorrect('  THE   quick, brown fox! ', 'The quick brown fox'),
        isTrue,
      );
    });

    test('does not expand contractions or accept synonyms', () {
      expect(isAnswerCorrect("don't", 'do not'), isFalse);
      expect(isAnswerCorrect('colour', 'color'), isFalse);
    });
  });
}

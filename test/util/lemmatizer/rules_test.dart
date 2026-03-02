import 'package:jadb/util/lemmatizer/lemmatizer.dart';
import 'package:jadb/util/lemmatizer/rules.dart';
import 'package:test/test.dart';

void main() {
  test('Assert lemmatizerRulesByWordClass is correct', () {
    for (final entry in lemmatizationRulesByWordClass.entries) {
      final WordClass wordClass = entry.key;
      final List<LemmatizationRule> rules = entry.value;
      for (final LemmatizationRule rule in rules) {
        expect(wordClass, rule.wordClass);
      }
    }
  });
}

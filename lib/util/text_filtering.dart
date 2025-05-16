/// The string version of a regex that will match any Unified CJK Character.
/// This includes the ranges (), ()
///
/// See https://www.regular-expressions.info/unicode.html
///
/// Remember to turn on the unicode flag when making a new RegExp.
const String rawCJKRegex = r'\p{Script=Hani}';

/// The string version of a regex that will match any katakana.
/// This includes the ranges (), ()
///
/// See https://www.regular-expressions.info/unicode.html
///
/// Remember to turn on the unicode flag when making a new RegExp.
const String rawKatakanaRegex = r'\p{Script=Katakana}';

/// The string version of a regex that will match any hiragana.
/// This includes the ranges (), ()
///
/// See https://www.regular-expressions.info/unicode.html
///
/// Remember to turn on the unicode flag when making a new RegExp.
const String rawHiraganaRegex = r'\p{Script=Hiragana}';

/// The string version of a regex that will match any kanji.
/// This includes the ranges (), ()
///
/// See https://www.regular-expressions.info/unicode.html
///
/// Remember to turn on the unicode flag when making a new RegExp.
const String rawKanjiRegex = r'[\u3400-\u4DB5\u4E00-\u9FCB\uF900-\uFA6A]';


final RegExp cjkRegex = RegExp(rawCJKRegex, unicode: true);
final RegExp katakanaRegex = RegExp(rawKatakanaRegex, unicode: true);
final RegExp hiraganaRegex = RegExp(rawHiraganaRegex, unicode: true);
final RegExp kanjiRegex = RegExp(rawKanjiRegex, unicode: true);

List<String> filterKanjiSuggestions(String string) {
  return kanjiRegex
      .allMatches(string)
      .map((match) => match.group(0))
      .where((element) => element != null)
      .map((element) => element!)
      .toList();
}

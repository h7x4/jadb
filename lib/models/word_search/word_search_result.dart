import 'package:jadb/models/common/jlpt_level.dart';
import 'package:jadb/models/jmdict/jmdict_kanji_info.dart';
import 'package:jadb/models/jmdict/jmdict_reading_info.dart';
import 'package:jadb/models/word_search/word_search_ruby.dart';
import 'package:jadb/models/word_search/word_search_sense.dart';
import 'package:jadb/models/word_search/word_search_sources.dart';

/// A class representing a single dictionary entry from a word search.
class WordSearchResult {
  /// The score of the entry, used for sorting results.
  final int score;

  /// The ID of the entry in the database.
  final int entryId;

  /// Whether the word is common or not.
  final bool isCommon;

  /// The variants of the word in Japanese.
  final List<WordSearchRuby> japanese;

  /// Extra information about the kanji used in the word.
  final Map<String, JMdictKanjiInfo> kanjiInfo;

  /// Extra information about the kana used in the word.
  final Map<String, JMdictReadingInfo> readingInfo;

  /// The meanings of the word, including parts of speech and other information.
  final List<WordSearchSense> senses;

  /// The JLPT level of the word.
  final JlptLevel jlptLevel;

  /// A class listing the sources used to make up the data for this word search result.
  final WordSearchSources sources;

  // TODO: Create a list containing pointers to the matched parts of the word (either kanjiInfo, readingInfo, senses),
  //       as well as spans for the subpart of the string that matched. This will be used for highlighting, and displaying
  //       alternative kanji/kana forms later on.

  const WordSearchResult({
    required this.score,
    required this.entryId,
    required this.isCommon,
    required this.japanese,
    required this.kanjiInfo,
    required this.readingInfo,
    required this.senses,
    required this.jlptLevel,
    required this.sources,
  });

  Map<String, dynamic> toJson() => {
    '_score': score,
    'entryId': entryId,
    'isCommon': isCommon,
    'japanese': japanese.map((e) => e.toJson()).toList(),
    'kanjiInfo': kanjiInfo.map((key, value) => MapEntry(key, value.toJson())),
    'readingInfo': readingInfo.map(
      (key, value) => MapEntry(key, value.toJson()),
    ),
    'senses': senses.map((e) => e.toJson()).toList(),
    'jlptLevel': jlptLevel.toJson(),
    'sources': sources.toJson(),
  };

  factory WordSearchResult.fromJson(Map<String, dynamic> json) =>
      WordSearchResult(
        score: json['_score'] as int,
        entryId: json['entryId'] as int,
        isCommon: json['isCommon'] as bool,
        japanese: (json['japanese'] as List<dynamic>)
            .map((e) => WordSearchRuby.fromJson(e))
            .toList(),
        kanjiInfo: (json['kanjiInfo'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, JMdictKanjiInfo.fromJson(value)),
        ),
        readingInfo: (json['readingInfo'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, JMdictReadingInfo.fromJson(value)),
        ),
        senses: (json['senses'] as List<dynamic>)
            .map((e) => WordSearchSense.fromJson(e))
            .toList(),
        jlptLevel: JlptLevel.fromJson(json['jlptLevel'] as Object?),
        sources: WordSearchSources.fromJson(json['sources']),
      );

  factory WordSearchResult.empty() => WordSearchResult(
    score: 0,
    entryId: 0,
    isCommon: false,
    japanese: [],
    kanjiInfo: {},
    readingInfo: {},
    senses: [],
    jlptLevel: JlptLevel.none,
    sources: WordSearchSources.empty(),
  );

  String _formatJapaneseWord(WordSearchRuby word) =>
      word.furigana == null ? word.base : '${word.base} (${word.furigana})';

  @override
  String toString() {
    final japaneseWord = _formatJapaneseWord(japanese[0]);
    final isCommonString = isCommon ? '(C)' : '';
    final jlptLevelString = '(${jlptLevel.toString()})';

    return '''
$score | [$entryId] $japaneseWord $isCommonString $jlptLevelString
      Other forms: ${japanese.skip(1).map(_formatJapaneseWord).join(', ')}
      Senses: ${senses.map((s) => s.englishDefinitions).join(', ')}
    '''
        .trim();
  }
}

import 'package:jadb/models/common/jlpt_level.dart';
import 'package:jadb/models/jmdict/jmdict_kanji_info.dart';
import 'package:jadb/models/jmdict/jmdict_misc.dart';
import 'package:jadb/models/jmdict/jmdict_reading_info.dart';
import 'package:jadb/models/word_search/word_search_housou_kinshi_yougo.dart';
import 'package:jadb/models/word_search/word_search_language_source.dart';
import 'package:jadb/models/word_search/word_search_match_span.dart';
import 'package:jadb/models/word_search/word_search_ruby.dart';
import 'package:jadb/models/word_search/word_search_sense.dart';
import 'package:jadb/models/word_search/word_search_sources.dart';
import 'package:jadb/search/word_search/word_search.dart';
import 'package:jadb/util/romaji_transliteration.dart';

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

  // TODO: there is a lot more info to collect in the languageSource data

  /// Information about the origin of the word, if loaned from another language.
  final List<WordSearchLanguageSource> languageSource;

  /// Extra notes about the entry
  final List<String> info;

  /// The JLPT level of the word.
  final JlptLevel jlptLevel;

  /// Forms of this word that are avoided in broadcasting.
  final List<WordSearchHousouKinshiYougo> housouKinshiYougo;

  /// A class listing the sources used to make up the data for this word search result.
  final WordSearchSources sources;

  /// A list of spans, specifying which part of this word result matched the search keyword.
  ///
  /// Note that this is considered ephemeral data - it does not originate from the dictionary,
  /// and unlike the rest of the class it varies based on external information (the searchword).
  /// It will *NOT* be exported to JSON, but can be reinferred by invoking [inferMatchSpans] with
  /// the original searchword.
  List<WordSearchMatchSpan>? matchSpans;

  /// Whether the first item in [japanese] contains kanji that likely is rare.
  bool get hasUnusualKanji =>
      (japanese.first.furigana != null &&
          kanjiInfo[japanese.first.base] == JMdictKanjiInfo.rK) ||
      senses.where((sense) => sense.misc.contains(JMdictMisc.onlyKana)).length >
          (senses.length / 2);

  /// All contents of [japanese], transliterated to romaji
  List<String> get romaji => japanese
      .map((word) => transliterateKanaToLatin(word.furigana ?? word.base))
      .toList();

  /// All contents of [japanase], where the furigana has either been transliterated to romaji, or
  /// contains the furigana transliteration of [WordSearchRuby.base].
  List<WordSearchRuby> get romajiRubys => japanese
      .map(
        (word) => WordSearchRuby(
          base: word.base,
          furigana: word.furigana != null
              ? transliterateKanaToLatin(word.furigana!)
              : transliterateKanaToLatin(word.base),
        ),
      )
      .toList();

  /// The same list of spans as [matchSpans], but the positions have been adjusted for romaji conversion
  ///
  /// This is mostly useful in conjunction with [romajiRubys].
  List<WordSearchMatchSpan>? get romajiMatchSpans {
    if (matchSpans == null) {
      return null;
    }

    throw UnimplementedError('Not yet implemented');
  }

  WordSearchResult({
    required this.score,
    required this.entryId,
    required this.isCommon,
    required this.japanese,
    required this.kanjiInfo,
    required this.readingInfo,
    required this.senses,
    required this.languageSource,
    required this.info,
    required this.jlptLevel,
    this.housouKinshiYougo = const [],
    required this.sources,
    this.matchSpans,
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
    'languageSource': languageSource.map((e) => e.toJson()).toList(),
    'info': info,
    'jlptLevel': jlptLevel.toJson(),
    'housouKinshiYougo': housouKinshiYougo.map((e) => e.toJson()).toList(),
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
        languageSource: (json['languageSource'] as List<dynamic>)
            .map((e) => WordSearchLanguageSource.fromJson(e))
            .toList(),
        info: List<String>.from(json['info']),
        jlptLevel: JlptLevel.fromJson(json['jlptLevel'] as Object?),
        housouKinshiYougo: (json['housouKinshiYougo'] as List<dynamic>? ?? [])
            .map((e) => WordSearchHousouKinshiYougo.fromJson(e))
            .toList(),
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
    languageSource: [],
    info: [],
    jlptLevel: JlptLevel.none,
    sources: WordSearchSources.empty(),
  );

  /// Infers which part(s) of this word search result matched the search keyword, and populates [matchSpans] accordingly.
  void inferMatchSpans(
    String searchword, {
    SearchMode searchMode = SearchMode.auto,
  }) {
    // TODO: handle wildcards like '?' and '*' when that becomes supported in the search.
    // TODO: If the searchMode is provided, we can use that to narrow down which part of the word search results to look at.

    final regex = RegExp(RegExp.escape(searchword));
    final matchSpans = <WordSearchMatchSpan>[];

    for (final (i, japanese) in japanese.indexed) {
      final baseMatches = regex.allMatches(japanese.base);
      matchSpans.addAll(
        baseMatches.map(
          (match) => WordSearchMatchSpan(
            spanType: WordSearchMatchSpanType.kanji,
            index: i,
            start: match.start,
            end: match.end,
          ),
        ),
      );

      if (japanese.furigana != null) {
        final furiganaMatches = regex.allMatches(japanese.furigana!);
        matchSpans.addAll(
          furiganaMatches.map(
            (match) => WordSearchMatchSpan(
              spanType: WordSearchMatchSpanType.kana,
              index: i,
              start: match.start,
              end: match.end,
            ),
          ),
        );
      }
    }

    for (final (i, sense) in senses.indexed) {
      for (final (k, definition) in sense.englishDefinitions.indexed) {
        final definitionMatches = regex.allMatches(definition);
        matchSpans.addAll(
          definitionMatches.map(
            (match) => WordSearchMatchSpan(
              spanType: WordSearchMatchSpanType.sense,
              index: i,
              subIndex: k,
              start: match.start,
              end: match.end,
            ),
          ),
        );
      }
    }

    this.matchSpans = matchSpans;
  }

  static String _formatJapaneseWord(WordSearchRuby word) =>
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

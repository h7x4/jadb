import 'package:collection/collection.dart';
import 'package:jadb/models/common/jlpt_level.dart';
import 'package:jadb/models/jmdict/jmdict_dialect.dart';
import 'package:jadb/models/jmdict/jmdict_field.dart';
import 'package:jadb/models/jmdict/jmdict_kanji_info.dart';
import 'package:jadb/models/jmdict/jmdict_misc.dart';
import 'package:jadb/models/jmdict/jmdict_pos.dart';
import 'package:jadb/models/jmdict/jmdict_reading_info.dart';
import 'package:jadb/models/word_search/word_search_housou_kinshi_yougo.dart';
import 'package:jadb/models/word_search/word_search_language_source.dart';
import 'package:jadb/models/word_search/word_search_result.dart';
import 'package:jadb/models/word_search/word_search_ruby.dart';
import 'package:jadb/models/word_search/word_search_sense.dart';
import 'package:jadb/models/word_search/word_search_sources.dart';
import 'package:jadb/models/word_search/word_search_xref_entry.dart';
import 'package:jadb/search/word_search/data_query.dart';
import 'package:jadb/search/word_search/entry_id_query.dart';

typedef _Rows = List<Map<String, Object?>>;

Map<int, _Rows> _groupBy(_Rows rows, String column) =>
    rows.groupListsBy((row) => row[column] as int);

/// The rows of a [LinearWordQueryData], grouped by various ids
class _GroupedWordQueryData {
  final Set<int> commonEntryIds;

  // By `entryId`
  final Map<int, _Rows> senses;
  final Map<int, _Rows> readingElements;
  final Map<int, _Rows> kanjiElements;
  final Map<int, _Rows> jlptTags;
  final Map<int, _Rows> housouKinshiYougo;
  final Map<int, _Rows> entryInfos;
  final Map<int, _Rows> entryLanguageSources;

  // By `elementId`
  final Map<int, _Rows> readingElementInfos;
  final Map<int, _Rows> readingElementRestrictions;
  final Map<int, _Rows> kanjiElementInfos;

  // By `wordId`
  final Map<int, _Rows> housouKinshiYougoSenses;
  final Map<int, _Rows> housouKinshiYougoReplacements;

  // By `senseId`
  final Map<int, _Rows> senseAntonyms;
  final Map<int, _Rows> senseDialects;
  final Map<int, _Rows> senseFields;
  final Map<int, _Rows> senseGlossaries;
  final Map<int, _Rows> senseInfos;
  final Map<int, _Rows> senseMiscs;
  final Map<int, _Rows> sensePOSs;
  final Map<int, _Rows> senseRestrictedToKanjis;
  final Map<int, _Rows> senseRestrictedToReadings;
  final Map<int, _Rows> senseSeeAlsos;
  final Map<int, _Rows> senseSynonyms;

  final _GroupedWordQueryData? senseAntonymData;
  final _GroupedWordQueryData? senseSeeAlsoData;
  final _GroupedWordQueryData? senseSynonymData;

  _GroupedWordQueryData(LinearWordQueryData data)
    : commonEntryIds = {
        for (final entry in data.commonEntries) entry['entryId'] as int,
      },
      senses = _groupBy(data.senses, 'entryId'),
      readingElements = _groupBy(data.readingElements, 'entryId'),
      kanjiElements = _groupBy(data.kanjiElements, 'entryId'),
      jlptTags = _groupBy(data.jlptTags, 'entryId'),
      housouKinshiYougo = _groupBy(data.housouKinshiYougo, 'entryId'),
      entryInfos = _groupBy(data.entryInfos, 'entryId'),
      entryLanguageSources = _groupBy(data.entryLanguageSources, 'entryId'),
      readingElementInfos = _groupBy(data.readingElementInfos, 'elementId'),
      readingElementRestrictions = _groupBy(
        data.readingElementRestrictions,
        'elementId',
      ),
      kanjiElementInfos = _groupBy(data.kanjiElementInfos, 'elementId'),
      housouKinshiYougoSenses = _groupBy(
        data.housouKinshiYougoSenses,
        'wordId',
      ),
      housouKinshiYougoReplacements = _groupBy(
        data.housouKinshiYougoReplacements,
        'wordId',
      ),
      senseAntonyms = _groupBy(data.senseAntonyms, 'senseId'),
      senseDialects = _groupBy(data.senseDialects, 'senseId'),
      senseFields = _groupBy(data.senseFields, 'senseId'),
      senseGlossaries = _groupBy(data.senseGlossaries, 'senseId'),
      senseInfos = _groupBy(data.senseInfos, 'senseId'),
      senseMiscs = _groupBy(data.senseMiscs, 'senseId'),
      sensePOSs = _groupBy(data.sensePOSs, 'senseId'),
      senseRestrictedToKanjis = _groupBy(
        data.senseRestrictedToKanjis,
        'senseId',
      ),
      senseRestrictedToReadings = _groupBy(
        data.senseRestrictedToReadings,
        'senseId',
      ),
      senseSeeAlsos = _groupBy(data.senseSeeAlsos, 'senseId'),
      senseSynonyms = _groupBy(data.senseSynonyms, 'senseId'),
      senseAntonymData = _maybeGroup(data.senseAntonymData),
      senseSeeAlsoData = _maybeGroup(data.senseSeeAlsoData),
      senseSynonymData = _maybeGroup(data.senseSynonymData);

  static _GroupedWordQueryData? _maybeGroup(LinearWordQueryData? data) =>
      data == null ? null : _GroupedWordQueryData(data);
}

List<WordSearchResult> regroupWordSearchResults({
  required List<ScoredEntryId> entryIds,
  required LinearWordQueryData linearWordQueryData,
}) {
  final data = _GroupedWordQueryData(linearWordQueryData);
  return [
    for (final ScoredEntryId(:entryId, :score) in entryIds)
      _regroupEntry(entryId, score, data),
  ];
}

WordSearchResult _regroupEntry(
  int entryId,
  int score,
  _GroupedWordQueryData data,
) {
  final jlptLevel =
      data.jlptTags[entryId]
          ?.map((e) => JlptLevel.fromString(e['jlptLevel'] as String?))
          .sorted((a, b) => b.compareTo(a))
          .firstOrNull ??
      JlptLevel.none;

  final words = _regroupWords(entryId, data);

  return WordSearchResult(
    score: score,
    entryId: entryId,
    isCommon: data.commonEntryIds.contains(entryId),
    japanese: words.rubys,
    kanjiInfo: words.kanjiInfos,
    readingInfo: words.readingInfos,
    senses: [
      for (final sense in data.senses[entryId] ?? const [])
        _regroupSense(sense['senseId'] as int, data),
    ],
    languageSource: [
      for (final e in data.entryLanguageSources[entryId] ?? const [])
        WordSearchLanguageSource(
          language: e['language'] as String,
          phrase: e['phrase'] as String?,
          fullyDescribesSense: e['fullyDescribesSense'] == 1,
          constructedFromSmallerWords: e['constructedFromSmallerWords'] == 1,
        ),
    ],
    info: [
      for (final e in data.entryInfos[entryId] ?? const []) e['info'] as String,
    ],
    jlptLevel: jlptLevel,
    housouKinshiYougo: [
      for (final word in data.housouKinshiYougo[entryId] ?? const [])
        WordSearchHousouKinshiYougo(
          word: word['word'] as String,
          reading: word['reading'] as String,
          notes: word['notes'] as String?,
          senseIndices: [
            for (final sense
                in data.housouKinshiYougoSenses[word['wordId']] ?? const [])
              (sense['senseId'] as int) % 100,
          ],
          replacements: [
            for (final replacement
                in data.housouKinshiYougoReplacements[word['wordId']] ??
                    const [])
              WordSearchHousouKinshiYougoReplacement(
                word: replacement['word'] as String,
                reading: replacement['reading'] as String,
                entryId: replacement['entryId'] as int?,
              ),
          ],
        ),
    ],
    sources: const WordSearchSources(jmdict: true, jmnedict: false),
  );
}

class GroupedWordResult {
  final List<WordSearchRuby> rubys;
  final Map<String, JMdictReadingInfo> readingInfos;
  final Map<String, JMdictKanjiInfo> kanjiInfos;

  const GroupedWordResult({
    required this.rubys,
    required this.readingInfos,
    required this.kanjiInfos,
  });
}

GroupedWordResult _regroupWords(int entryId, _GroupedWordQueryData data) {
  final List<WordSearchRuby> rubys = [];

  final kanjiElements = data.kanjiElements[entryId] ?? const [];
  final readingElements = data.readingElements[entryId] ?? const [];

  for (final readingElement in readingElements) {
    final reading = readingElement['reading'] as String;

    if (readingElement['readingDoesNotMatchKanji'] == 1 ||
        kanjiElements.isEmpty) {
      rubys.add(WordSearchRuby(base: reading));
      continue;
    }

    final restrictions =
        data.readingElementRestrictions[readingElement['elementId']];

    for (final kanjiElement in kanjiElements) {
      final kanji = kanjiElement['reading'] as String;

      if (restrictions != null &&
          !restrictions.any((element) => element['restriction'] == kanji)) {
        continue;
      }

      rubys.add(WordSearchRuby(base: kanji, furigana: reading));
    }
  }

  assert(rubys.isNotEmpty, 'No readings found for entryId: $entryId');

  return GroupedWordResult(
    rubys: rubys,
    readingInfos: {
      for (final element in readingElements)
        for (final info
            in data.readingElementInfos[element['elementId']] ?? const [])
          element['reading'] as String: JMdictReadingInfo.fromId(
            info['info'] as String,
          ),
    },
    kanjiInfos: {
      for (final element in kanjiElements)
        for (final info
            in data.kanjiElementInfos[element['elementId']] ?? const [])
          element['reading'] as String: JMdictKanjiInfo.fromId(
            info['info'] as String,
          ),
    },
  );
}

List<WordSearchXrefEntry> _regroupXrefs(
  _Rows? xrefs,
  _GroupedWordQueryData? xrefData,
) => [
  for (final xref in xrefs ?? const [])
    WordSearchXrefEntry(
      entryId: xref['xrefEntryId'] as int,
      baseWord: xref['base'] as String,
      furigana: xref['furigana'] as String?,
      senseIndex: xref['xrefSense'] as int?,
      xrefResult: xrefData == null
          ? null
          : _regroupEntry(xref['xrefEntryId'] as int, 0, xrefData),
    ),
];

WordSearchSense _regroupSense(int senseId, _GroupedWordQueryData data) {
  List<T> values<T>(
    Map<int, _Rows> rows,
    String column,
    T Function(String value) convert,
  ) => [
    for (final row in rows[senseId] ?? const []) convert(row[column] as String),
  ];

  String unchanged(String value) => value;

  return WordSearchSense(
    englishDefinitions: values(data.senseGlossaries, 'phrase', unchanged),
    partsOfSpeech: values(data.sensePOSs, 'pos', JMdictPOS.fromId),
    seeAlso: _regroupXrefs(data.senseSeeAlsos[senseId], data.senseSeeAlsoData),
    antonyms: _regroupXrefs(data.senseAntonyms[senseId], data.senseAntonymData),
    synonyms: _regroupXrefs(data.senseSynonyms[senseId], data.senseSynonymData),
    restrictedToReading: values(
      data.senseRestrictedToReadings,
      'reading',
      unchanged,
    ),
    restrictedToKanji: values(
      data.senseRestrictedToKanjis,
      'reading',
      unchanged,
    ),
    fields: values(data.senseFields, 'field', JMdictField.fromId),
    dialects: values(data.senseDialects, 'dialect', JMdictDialect.fromId),
    misc: values(data.senseMiscs, 'misc', JMdictMisc.fromId),
    info: values(data.senseInfos, 'info', unchanged),
  );
}

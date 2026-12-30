import 'package:collection/collection.dart';
import 'package:jadb/models/common/jlpt_level.dart';
import 'package:jadb/models/jmdict/jmdict_dialect.dart';
import 'package:jadb/models/jmdict/jmdict_field.dart';
import 'package:jadb/models/jmdict/jmdict_kanji_info.dart';
import 'package:jadb/models/jmdict/jmdict_misc.dart';
import 'package:jadb/models/jmdict/jmdict_pos.dart';
import 'package:jadb/models/jmdict/jmdict_reading_info.dart';
import 'package:jadb/models/word_search/word_search_result.dart';
import 'package:jadb/models/word_search/word_search_ruby.dart';
import 'package:jadb/models/word_search/word_search_sense.dart';
import 'package:jadb/models/word_search/word_search_sense_language_source.dart';
import 'package:jadb/models/word_search/word_search_sources.dart';
import 'package:jadb/models/word_search/word_search_xref_entry.dart';
import 'package:jadb/search/word_search/data_query.dart';
import 'package:jadb/search/word_search/entry_id_query.dart';

List<WordSearchResult> regroupWordSearchResults({
  required List<ScoredEntryId> entryIds,
  required LinearWordQueryData linearWordQueryData,
}) {
  final List<WordSearchResult> results = [];

  final commonEntryIds = linearWordQueryData.commonEntries
      .map((entry) => entry['entryId'] as int)
      .toSet();

  for (final scoredEntryId in entryIds) {
    final List<Map<String, Object?>> entryReadingElements = linearWordQueryData
        .readingElements
        .where((element) => element['entryId'] == scoredEntryId.entryId)
        .toList();

    final List<Map<String, Object?>> entryKanjiElements = linearWordQueryData
        .kanjiElements
        .where((element) => element['entryId'] == scoredEntryId.entryId)
        .toList();

    final List<Map<String, Object?>> entryJlptTags = linearWordQueryData
        .jlptTags
        .where((element) => element['entryId'] == scoredEntryId.entryId)
        .toList();

    final jlptLevel =
        entryJlptTags
            .map((e) => JlptLevel.fromString(e['jlptLevel'] as String?))
            .sorted((a, b) => b.compareTo(a))
            .firstOrNull ??
        JlptLevel.none;

    final isCommon = commonEntryIds.contains(scoredEntryId.entryId);

    final List<Map<String, Object?>> entrySenses = linearWordQueryData.senses
        .where((element) => element['entryId'] == scoredEntryId.entryId)
        .toList();

    final GroupedWordResult entryReadingElementsGrouped = _regroupWords(
      entryId: scoredEntryId.entryId,
      readingElements: entryReadingElements,
      kanjiElements: entryKanjiElements,
      readingElementInfos: linearWordQueryData.readingElementInfos,
      readingElementRestrictions:
          linearWordQueryData.readingElementRestrictions,
      kanjiElementInfos: linearWordQueryData.kanjiElementInfos,
    );

    final List<WordSearchSense> entrySensesGrouped = _regroupSenses(
      senses: entrySenses,
      senseAntonyms: linearWordQueryData.senseAntonyms,
      senseDialects: linearWordQueryData.senseDialects,
      senseFields: linearWordQueryData.senseFields,
      senseGlossaries: linearWordQueryData.senseGlossaries,
      senseInfos: linearWordQueryData.senseInfos,
      senseLanguageSources: linearWordQueryData.senseLanguageSources,
      senseMiscs: linearWordQueryData.senseMiscs,
      sensePOSs: linearWordQueryData.sensePOSs,
      senseRestrictedToKanjis: linearWordQueryData.senseRestrictedToKanjis,
      senseRestrictedToReadings: linearWordQueryData.senseRestrictedToReadings,
      senseSeeAlsos: linearWordQueryData.senseSeeAlsos,
      senseSynonyms: linearWordQueryData.senseSynonyms,
      exampleSentences: linearWordQueryData.exampleSentences,
      senseSeeAlsosXrefData: linearWordQueryData.senseSeeAlsoData,
      senseAntonymsXrefData: linearWordQueryData.senseAntonymData,
      senseSynonymsXrefData: linearWordQueryData.senseSynonymData,
    );

    results.add(
      WordSearchResult(
        score: scoredEntryId.score,
        entryId: scoredEntryId.entryId,
        isCommon: isCommon,
        japanese: entryReadingElementsGrouped.rubys,
        kanjiInfo: entryReadingElementsGrouped.kanjiInfos,
        readingInfo: entryReadingElementsGrouped.readingInfos,
        senses: entrySensesGrouped,
        info: linearWordQueryData.entryInfos
            .where((element) => element['entryId'] == scoredEntryId.entryId)
            .map((e) => e['info'] as String)
            .toList(),
        jlptLevel: jlptLevel,
        sources: const WordSearchSources(jmdict: true, jmnedict: false),
      ),
    );
  }

  return results;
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

GroupedWordResult _regroupWords({
  required int entryId,
  required List<Map<String, Object?>> kanjiElements,
  required List<Map<String, Object?>> kanjiElementInfos,
  required List<Map<String, Object?>> readingElements,
  required List<Map<String, Object?>> readingElementInfos,
  required List<Map<String, Object?>> readingElementRestrictions,
}) {
  final List<WordSearchRuby> rubys = [];

  final kanjiElements_ = kanjiElements
      .where((element) => element['entryId'] == entryId)
      .toList();

  final readingElements_ = readingElements
      .where((element) => element['entryId'] == entryId)
      .toList();

  final readingElementRestrictions_ = readingElementRestrictions
      .where((element) => element['entryId'] == entryId)
      .toList();

  for (final readingElement in readingElements_) {
    if (readingElement['doesNotMatchKanji'] == 1 || kanjiElements_.isEmpty) {
      final ruby = WordSearchRuby(base: readingElement['reading'] as String);
      rubys.add(ruby);

      continue;
    }

    for (final kanjiElement in kanjiElements_) {
      final kanji = kanjiElement['reading'] as String;
      final reading = readingElement['reading'] as String;

      final restrictions = readingElementRestrictions_
          .where((element) => element['reading'] == reading)
          .toList();

      if (restrictions.isNotEmpty &&
          !restrictions.any((element) => element['restriction'] == kanji)) {
        continue;
      }

      final ruby = WordSearchRuby(base: kanji, furigana: reading);
      rubys.add(ruby);
    }
  }

  assert(rubys.isNotEmpty, 'No readings found for entryId: $entryId');

  final Map<int, String> readingElementIdsToReading = {
    for (final element in readingElements_)
      element['elementId'] as int: element['reading'] as String,
  };

  final Map<int, String> kanjiElementIdsToReading = {
    for (final element in kanjiElements_)
      element['elementId'] as int: element['reading'] as String,
  };

  final readingElementInfos_ = readingElementInfos
      .where((element) => element['entryId'] == entryId)
      .toList();

  final kanjiElementInfos_ = kanjiElementInfos
      .where((element) => element['entryId'] == entryId)
      .toList();

  return GroupedWordResult(
    rubys: rubys,
    readingInfos: {
      for (final rei in readingElementInfos_)
        readingElementIdsToReading[rei['elementId'] as int]!:
            JMdictReadingInfo.fromId(rei['info'] as String),
    },
    kanjiInfos: {
      for (final kei in kanjiElementInfos_)
        kanjiElementIdsToReading[kei['elementId'] as int]!:
            JMdictKanjiInfo.fromId(kei['info'] as String),
    },
  );
}

List<WordSearchXrefEntry> _regroupXrefs(
  List<Map<String, Object?>> xrefs,
  LinearWordQueryData? xrefData,
) {
  final xrefResults = xrefData != null
      ? regroupWordSearchResults(
          entryIds: xrefs
              .map((e) => ScoredEntryId(e['xrefEntryId'] as int, 0))
              .toList(),
          linearWordQueryData: xrefData,
        )
      : null;

  return [
    for (final (i, xref) in xrefs.indexed)
      WordSearchXrefEntry(
        entryId: xref['xrefEntryId'] as int,
        baseWord: xref['base'] as String,
        furigana: xref['furigana'] as String?,
        senseIndex: xref['xrefSense'] as int?,
        xrefResult: xrefResults?[i],
      ),
  ];
}

List<WordSearchSense> _regroupSenses({
  required List<Map<String, Object?>> senses,
  required List<Map<String, Object?>> senseAntonyms,
  required List<Map<String, Object?>> senseDialects,
  required List<Map<String, Object?>> senseFields,
  required List<Map<String, Object?>> senseGlossaries,
  required List<Map<String, Object?>> senseInfos,
  required List<Map<String, Object?>> senseLanguageSources,
  required List<Map<String, Object?>> senseMiscs,
  required List<Map<String, Object?>> sensePOSs,
  required List<Map<String, Object?>> senseRestrictedToKanjis,
  required List<Map<String, Object?>> senseRestrictedToReadings,
  required List<Map<String, Object?>> senseSeeAlsos,
  required List<Map<String, Object?>> senseSynonyms,
  required List<Map<String, Object?>> exampleSentences,
  required LinearWordQueryData? senseSeeAlsosXrefData,
  required LinearWordQueryData? senseAntonymsXrefData,
  required LinearWordQueryData? senseSynonymsXrefData,
}) {
  final groupedSenseAntonyms = senseAntonyms.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseDialects = senseDialects.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseFields = senseFields.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseGlossaries = senseGlossaries.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseInfos = senseInfos.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseLanguageSources = senseLanguageSources.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseMiscs = senseMiscs.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSensePOSs = sensePOSs.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseRestrictedToKanjis = senseRestrictedToKanjis.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseRestrictedToReadings = senseRestrictedToReadings
      .groupListsBy((element) => element['senseId'] as int);
  final groupedSenseSeeAlsos = senseSeeAlsos.groupListsBy(
    (element) => element['senseId'] as int,
  );
  final groupedSenseSynonyms = senseSynonyms.groupListsBy(
    (element) => element['senseId'] as int,
  );

  final List<WordSearchSense> result = [];
  for (final sense in senses) {
    final int senseId = sense['senseId'] as int;

    final antonyms = groupedSenseAntonyms[senseId] ?? [];
    final dialects = groupedSenseDialects[senseId] ?? [];
    final fields = groupedSenseFields[senseId] ?? [];
    final glossaries = groupedSenseGlossaries[senseId] ?? [];
    final infos = groupedSenseInfos[senseId] ?? [];
    final languageSources = groupedSenseLanguageSources[senseId] ?? [];
    final miscs = groupedSenseMiscs[senseId] ?? [];
    final pos = groupedSensePOSs[senseId] ?? [];
    final restrictedToKanjis = groupedSenseRestrictedToKanjis[senseId] ?? [];
    final restrictedToReadings =
        groupedSenseRestrictedToReadings[senseId] ?? [];
    final seeAlsos = groupedSenseSeeAlsos[senseId] ?? [];
    final synonyms = groupedSenseSynonyms[senseId] ?? [];

    final resultSense = WordSearchSense(
      englishDefinitions: glossaries.map((e) => e['phrase'] as String).toList(),
      partsOfSpeech: pos
          .map((e) => JMdictPOS.fromId(e['pos'] as String))
          .toList(),
      seeAlso: _regroupXrefs(seeAlsos, senseSeeAlsosXrefData),
      antonyms: _regroupXrefs(antonyms, senseAntonymsXrefData),
      synonyms: _regroupXrefs(synonyms, senseSynonymsXrefData),
      restrictedToReading: restrictedToReadings
          .map((e) => e['reading'] as String)
          .toList(),
      restrictedToKanji: restrictedToKanjis
          .map((e) => e['reading'] as String)
          .toList(),
      fields: fields
          .map((e) => JMdictField.fromId(e['field'] as String))
          .toList(),
      dialects: dialects
          .map((e) => JMdictDialect.fromId(e['dialect'] as String))
          .toList(),
      misc: miscs.map((e) => JMdictMisc.fromId(e['misc'] as String)).toList(),
      info: infos.map((e) => e['info'] as String).toList(),
      languageSource: languageSources
          .map(
            (e) => WordSearchSenseLanguageSource(
              language: e['language'] as String,
              phrase: e['phrase'] as String?,
              fullyDescribesSense: e['fullyDescribesSense'] == 1,
              constructedFromSmallerWords:
                  e['constructedFromSmallerWords'] == 1,
            ),
          )
          .toList(),
    );

    result.add(resultSense);
  }

  return result;
}

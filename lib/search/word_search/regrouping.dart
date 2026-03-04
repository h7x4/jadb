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

  final Set<int> commonEntryIds = linearWordQueryData.commonEntries
      .map((entry) => entry['entryId'] as int)
      .toSet();

  final Map<int, List<Map<String, Object?>>> entryReadingElementsByEntryId =
      linearWordQueryData.readingElements.groupListsBy(
        (element) => element['entryId'] as int,
      );

  final Map<int, List<Map<String, Object?>>> entryKanjiElementsByEntryId =
      linearWordQueryData.kanjiElements.groupListsBy(
        (element) => element['entryId'] as int,
      );

  final Map<int, int> elementIdToEntryId = {
    for (final element in linearWordQueryData.readingElements)
      element['elementId'] as int: element['entryId'] as int,
    for (final element in linearWordQueryData.kanjiElements)
      element['elementId'] as int: element['entryId'] as int,
  };

  final Map<int, List<Map<String, Object?>>> entryReadingElementInfosByEntryId =
      linearWordQueryData.readingElementInfos.groupListsBy(
        (element) => elementIdToEntryId[element['elementId'] as int]!,
      );

  final Map<int, List<Map<String, Object?>>> entryKanjiElementInfosByEntryId =
      linearWordQueryData.kanjiElementInfos.groupListsBy(
        (element) => elementIdToEntryId[element['elementId'] as int]!,
      );

  final Map<int, List<Map<String, Object?>>>
  entryReadingElementRestrictionsByEntryId = linearWordQueryData
      .readingElementRestrictions
      .groupListsBy(
        (element) => elementIdToEntryId[element['elementId'] as int]!,
      );

  final Map<int, JlptLevel> entryJlptTagsByEntryId = linearWordQueryData
      .jlptTags
      .groupSetsBy((element) => element['entryId'] as int)
      .map(
        (final key, final value) => MapEntry(
          key,
          value.map((e) => JlptLevel.fromString(e['jlptLevel'] as String?)).min,
        ),
      );

  final Map<int, List<Map<String, Object?>>> entrySensesByEntryId =
      linearWordQueryData.senses.groupListsBy(
        (element) => element['entryId'] as int,
      );

  for (final scoredEntryId in entryIds) {
    final List<Map<String, Object?>> entryReadingElements =
        entryReadingElementsByEntryId[scoredEntryId.entryId] ?? const [];
    final List<Map<String, Object?>> entryKanjiElements =
        entryKanjiElementsByEntryId[scoredEntryId.entryId] ?? const [];
    final List<Map<String, Object?>> entryReadingElementInfos =
        entryReadingElementInfosByEntryId[scoredEntryId.entryId] ?? const [];
    final List<Map<String, Object?>> entryKanjiElementInfos =
        entryKanjiElementInfosByEntryId[scoredEntryId.entryId] ?? const [];
    final List<Map<String, Object?>> entryReadingElementRestrictions =
        entryReadingElementRestrictionsByEntryId[scoredEntryId.entryId] ??
        const [];

    final GroupedWordResult entryReadingElementsGrouped = _regroupWords(
      kanjiElements: entryKanjiElements,
      kanjiElementInfos: entryKanjiElementInfos,
      readingElements: entryReadingElements,
      readingElementInfos: entryReadingElementInfos,
      readingElementRestrictions: entryReadingElementRestrictions,
    );

    final List<Map<String, Object?>> entrySenses =
        entrySensesByEntryId[scoredEntryId.entryId] ?? const [];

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
      exampleSentences: linearWordQueryData.exampleSentences,
      senseSeeAlsosXrefData: linearWordQueryData.senseSeeAlsoData,
      senseAntonymsXrefData: linearWordQueryData.senseAntonymData,
    );

    final bool isCommon = commonEntryIds.contains(scoredEntryId.entryId);
    final JlptLevel jlptLevel =
        entryJlptTagsByEntryId[scoredEntryId.entryId] ?? JlptLevel.none;

    results.add(
      WordSearchResult(
        score: scoredEntryId.score,
        entryId: scoredEntryId.entryId,
        isCommon: isCommon,
        japanese: entryReadingElementsGrouped.rubys,
        kanjiInfo: entryReadingElementsGrouped.kanjiInfos,
        readingInfo: entryReadingElementsGrouped.readingInfos,
        senses: entrySensesGrouped,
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
  required List<Map<String, Object?>> kanjiElements,
  required List<Map<String, Object?>> kanjiElementInfos,
  required List<Map<String, Object?>> readingElements,
  required List<Map<String, Object?>> readingElementInfos,
  required List<Map<String, Object?>> readingElementRestrictions,
}) {
  final List<WordSearchRuby> rubys = [];

  final Map<int, Set<String>> readingElementRestrictionsSet =
      readingElementRestrictions
          .groupSetsBy((element) => element['elementId'] as int)
          .map(
            (key, value) => MapEntry(
              key,
              value.map((e) => e['restriction'] as String).toSet(),
            ),
          );

  // Construct a cartesian product of kanji + readings, with exceptions made for items marked in `restrictions`.
  for (final readingElement in readingElements) {
    if (readingElement['doesNotMatchKanji'] == 1 || kanjiElements.isEmpty) {
      final ruby = WordSearchRuby(base: readingElement['reading'] as String);
      rubys.add(ruby);

      continue;
    }

    for (final kanjiElement in kanjiElements) {
      final kanji = kanjiElement['reading'] as String;
      final reading = readingElement['reading'] as String;

      // The 'restrictions' act as an allowlist, meaning that non-matching kanji elements should be ignored.
      final restrictions =
          readingElementRestrictionsSet[readingElement['elementId'] as int] ??
          {};
      if (restrictions.isNotEmpty && !restrictions.contains(kanji)) {
        continue;
      }

      final ruby = WordSearchRuby(base: kanji, furigana: reading);
      rubys.add(ruby);
    }
  }

  assert(
    rubys.isNotEmpty,
    'No readings found for entryId: ${kanjiElements.firstOrNull?['entryId'] ?? readingElements.firstOrNull?['entryId'] ?? '???'}',
  );

  final Map<int, String> readingElementIdsToReading = {
    for (final element in readingElements)
      element['elementId'] as int: element['reading'] as String,
  };

  final Map<int, String> kanjiElementIdsToReading = {
    for (final element in kanjiElements)
      element['elementId'] as int: element['reading'] as String,
  };

  return GroupedWordResult(
    rubys: rubys,
    readingInfos: {
      for (final rei in readingElementInfos)
        readingElementIdsToReading[rei['elementId'] as int]!:
            JMdictReadingInfo.fromId(rei['info'] as String),
    },
    kanjiInfos: {
      for (final kei in kanjiElementInfos)
        kanjiElementIdsToReading[kei['elementId'] as int]!:
            JMdictKanjiInfo.fromId(kei['info'] as String),
    },
  );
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
  required List<Map<String, Object?>> exampleSentences,
  required LinearWordQueryData? senseSeeAlsosXrefData,
  required LinearWordQueryData? senseAntonymsXrefData,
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

    final List<WordSearchResult> seeAlsosWordResults =
        senseSeeAlsosXrefData != null
        ? regroupWordSearchResults(
            entryIds: seeAlsos
                .map((e) => ScoredEntryId(e['xrefEntryId'] as int, 0))
                .toList(),
            linearWordQueryData: senseSeeAlsosXrefData,
          )
        : [];
    final List<WordSearchResult> antonymsWordResults =
        senseAntonymsXrefData != null
        ? regroupWordSearchResults(
            entryIds: antonyms
                .map((e) => ScoredEntryId(e['xrefEntryId'] as int, 0))
                .toList(),
            linearWordQueryData: senseAntonymsXrefData,
          )
        : [];

    final resultSense = WordSearchSense(
      englishDefinitions: glossaries.map((e) => e['phrase'] as String).toList(),
      partsOfSpeech: pos
          .map((e) => JMdictPOS.fromId(e['pos'] as String))
          .toList(),
      seeAlso: seeAlsos.asMap().entries.map<WordSearchXrefEntry>((mapEntry) {
        final i = mapEntry.key;
        final e = mapEntry.value;

        return WordSearchXrefEntry(
          entryId: e['xrefEntryId'] as int,
          baseWord: e['base'] as String,
          furigana: e['furigana'] as String?,
          ambiguous: e['ambiguous'] == 1,
          xrefResult: seeAlsosWordResults.isNotEmpty
              ? seeAlsosWordResults[i]
              : null,
        );
      }).toList(),
      antonyms: antonyms.asMap().entries.map<WordSearchXrefEntry>((mapEntry) {
        final i = mapEntry.key;
        final e = mapEntry.value;

        return WordSearchXrefEntry(
          entryId: e['xrefEntryId'] as int,
          baseWord: e['base'] as String,
          furigana: e['furigana'] as String?,
          ambiguous: e['ambiguous'] == 1,
          xrefResult: antonymsWordResults.isNotEmpty
              ? antonymsWordResults[i]
              : null,
        );
      }).toList(),
      restrictedToReading: restrictedToReadings
          .map((e) => e['reading'] as String)
          .toList(),
      restrictedToKanji: restrictedToKanjis
          .map((e) => e['kanji'] as String)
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

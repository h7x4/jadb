// TODO: Support globs

// TODO: Support tags

// TODO: Prefer original kana type when sorting results

// TODO: Support mixing kana and romaji
//
import 'package:jadb/models/word_search/word_search_result.dart';
import 'package:jadb/search/word_search/data_query.dart';
import 'package:jadb/search/word_search/entry_id_query.dart';
import 'package:jadb/search/word_search/regrouping.dart';
import 'package:jadb/table_names/jmdict.dart';
import 'package:sqflite_common/sqlite_api.dart';

enum SearchMode { Auto, English, Kanji, MixedKanji, Kana, MixedKana }

Future<List<WordSearchResult>?> searchWordWithDbConnection(
  DatabaseExecutor connection,
  String word, {
  SearchMode searchMode = SearchMode.Auto,
  int page = 0,
  int? pageSize,
}) async {
  if (word.isEmpty) {
    return null;
  }

  final int? offset = pageSize != null ? page * pageSize : null;
  final List<ScoredEntryId> entryIds = await fetchEntryIds(
    connection,
    word,
    searchMode,
    pageSize,
    offset,
  );

  if (entryIds.isEmpty) {
    // TODO: try conjugation search
    return [];
  }

  final LinearWordQueryData linearWordQueryData =
      await fetchLinearWordQueryData(
        connection,
        entryIds.map((e) => e.entryId).toList(),
      );

  final result = regroupWordSearchResults(
    entryIds: entryIds,
    readingElements: linearWordQueryData.readingElements,
    kanjiElements: linearWordQueryData.kanjiElements,
    jlptTags: linearWordQueryData.jlptTags,
    commonEntries: linearWordQueryData.commonEntries,
    senses: linearWordQueryData.senses,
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
    readingElementInfos: linearWordQueryData.readingElementInfos,
    readingElementRestrictions: linearWordQueryData.readingElementRestrictions,
    kanjiElementInfos: linearWordQueryData.kanjiElementInfos,
  );

  return result;
}

Future<int?> searchWordCountWithDbConnection(
  DatabaseExecutor connection,
  String word, {
  SearchMode searchMode = SearchMode.Auto,
}) async {
  if (word.isEmpty) {
    return null;
  }

  final int? entryIdCount = await fetchEntryIdCount(
    connection,
    word,
    searchMode,
  );

  return entryIdCount;
}

Future<WordSearchResult?> getWordByIdWithDbConnection(
  DatabaseExecutor connection,
  int id,
) async {
  if (id <= 0) {
    return null;
  }

  final exists = await connection
      .rawQuery(
        'SELECT EXISTS(SELECT 1 FROM "${JMdictTableNames.entry}" WHERE "entryId" = ?)',
        [id],
      )
      .then((value) => value.isNotEmpty && value.first.values.first == 1);

  if (!exists) {
    return null;
  }

  final LinearWordQueryData linearWordQueryData =
      await fetchLinearWordQueryData(connection, [id]);

  final result = regroupWordSearchResults(
    entryIds: [ScoredEntryId(id, 0)],
    readingElements: linearWordQueryData.readingElements,
    kanjiElements: linearWordQueryData.kanjiElements,
    jlptTags: linearWordQueryData.jlptTags,
    commonEntries: linearWordQueryData.commonEntries,
    senses: linearWordQueryData.senses,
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
    readingElementInfos: linearWordQueryData.readingElementInfos,
    readingElementRestrictions: linearWordQueryData.readingElementRestrictions,
    kanjiElementInfos: linearWordQueryData.kanjiElementInfos,
  );

  assert(
    result.length == 1,
    'Expected exactly one result for entryId $id, but got ${result.length}',
  );

  return result.firstOrNull;
}

Future<Map<int, WordSearchResult>> getWordsByIdsWithDbConnection(
  DatabaseExecutor connection,
  Set<int> ids,
) async {
  if (ids.isEmpty) {
    return {};
  }

  final LinearWordQueryData linearWordQueryData =
      await fetchLinearWordQueryData(connection, ids.toList());

  final List<ScoredEntryId> entryIds = ids
      .map((id) => ScoredEntryId(id, 0)) // Score is not used here
      .toList();

  final results = regroupWordSearchResults(
    entryIds: entryIds,
    readingElements: linearWordQueryData.readingElements,
    kanjiElements: linearWordQueryData.kanjiElements,
    jlptTags: linearWordQueryData.jlptTags,
    commonEntries: linearWordQueryData.commonEntries,
    senses: linearWordQueryData.senses,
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
    readingElementInfos: linearWordQueryData.readingElementInfos,
    readingElementRestrictions: linearWordQueryData.readingElementRestrictions,
    kanjiElementInfos: linearWordQueryData.kanjiElementInfos,
  );

  return {for (var r in results) r.entryId: r};
}

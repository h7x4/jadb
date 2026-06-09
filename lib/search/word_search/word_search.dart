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

enum SearchMode {
  /// Try to autodetect what is being searched for
  auto,

  /// Search for english words
  english,

  /// Search for the kanji reading of a word
  kanji,

  /// Search for the kanji reading of a word, mixed in with kana/romaji
  mixedKanji,

  /// Search for the kana reading of a word
  kana,

  /// Search for the kana reading of a word, mixed in with romaji
  mixedKana,
}

/// Searches for an input string, returning a list of results with their details. Returns null if the input string is empty.
Future<List<WordSearchResult>?> searchWordWithDbConnection(
  DatabaseExecutor connection,
  String word, {
  SearchMode searchMode = SearchMode.auto,
  bool fuzzyKana = true,
  int page = 0,
  int? pageSize,
}) async {
  if (word.trim().isEmpty) {
    return null;
  }

  final int? offset = pageSize != null ? page * pageSize : null;
  final List<ScoredEntryId> entryIds = await fetchEntryIds(
    connection,
    word,
    searchMode,
    fuzzyKana,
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
    linearWordQueryData: linearWordQueryData,
  );

  for (final resultEntry in result) {
    resultEntry.inferMatchSpans(word, searchMode: searchMode);
  }

  return result;
}

/// Searches for an input string, returning the amount of results that the search would yield without pagination.
Future<int?> searchWordCountWithDbConnection(
  DatabaseExecutor connection,
  String word, {
  SearchMode searchMode = SearchMode.auto,
  bool fuzzyKana = true,
}) async {
  if (word.isEmpty) {
    return null;
  }

  final int? entryIdCount = await fetchEntryIdCount(
    connection,
    word,
    searchMode,
    fuzzyKana,
  );

  return entryIdCount;
}

Future<Set<int>> filterWordIdsWithDbConnection(
  DatabaseExecutor connection,
  Iterable<int> ids,
) async {
  if (ids.isEmpty) {
    return {};
  }

  final Set<int> filteredIds = await connection
      .rawQuery(
        'SELECT "entryId" FROM "${JMdictTableNames.entry}" WHERE "entryId" IN (${ids.map((_) => '?').join(',')})',
        ids.toList(),
      )
      .then((rows) => rows.map((row) => row['entryId'] as int).toSet());

  return filteredIds;
}

/// Fetches a single word by its entry ID, returning null if not found.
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
    linearWordQueryData: linearWordQueryData,
  );

  assert(
    result.length == 1,
    'Expected exactly one result for entryId $id, but got ${result.length}',
  );

  return result.firstOrNull;
}

/// Fetches multiple words by their entry IDs, returning a map from entry ID to result.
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
    linearWordQueryData: linearWordQueryData,
  );

  return {for (var r in results) r.entryId: r};
}

import 'package:jadb/const_data/radicals.dart';
import 'package:jadb/models/kanji_search/kanji_search_result.dart';
import 'package:jadb/models/kanjivg/kanjivg_entry.dart';
import 'package:jadb/models/verify_tables.dart';
import 'package:jadb/models/word_search/word_search_result.dart';
import 'package:jadb/search/filter_kanji.dart';
import 'package:jadb/search/kanji_search.dart';
import 'package:jadb/search/kanji_vg_search.dart';
import 'package:jadb/search/radical_search.dart';
import 'package:jadb/search/versions.dart';
import 'package:jadb/search/word_search/word_search.dart';
import 'package:sqflite_common/sqlite_api.dart';

extension JaDBConnection on DatabaseExecutor {
  /// Ensure that the database contain all JaDB tables.
  ///
  /// This will throw an exception if any of the tables are missing.
  Future<void> jadbVerifyTables() => verifyTablesWithDbConnection(this);

  /// Search for a kanji in the database.
  Future<KanjiSearchResult?> jadbSearchKanji(String kanji) =>
      searchKanjiWithDbConnection(this, kanji);

  /// Search for a kanji in the database.
  Future<Map<String, KanjiSearchResult>> jadbGetManyKanji(
    Iterable<String> kanji,
  ) => searchManyKanjiWithDbConnection(this, kanji);

  /// Search for a KanjiVG graph in the database.
  Future<KanjiVGEntry?> jadbSearchKanjiVGGraph(
    String kanji, {
    bool includePathGroups = false,
  }) => searchKanjiVGGraphWithDbConnection(
    this,
    kanji,
    includePathGroups: includePathGroups,
  );

  /// Filter a list of characters, and return the ones that are listed in the kanji dictionary.
  Future<List<String>> filterKanji(
    Iterable<String> kanji, {
    bool deduplicate = false,
  }) => filterKanjiWithDbConnection(this, kanji, deduplicate);

  /// Search for a word in the database.
  Future<List<WordSearchResult>?> jadbSearchWord(
    String word, {
    SearchMode searchMode = SearchMode.auto,
    fuzzyKana = true,
    int page = 0,
    int? pageSize,
  }) => searchWordWithDbConnection(
    this,
    word,
    searchMode: searchMode,
    fuzzyKana: fuzzyKana,
    page: page,
    pageSize: pageSize,
  );

  /// Filter a list of word IDs, and return the ones that are listed in the word dictionary.
  Future<Set<int>> jadbFilterWordIds(Iterable<int> ids) =>
      filterWordIdsWithDbConnection(this, ids);

  /// Get a word by its ID. Returns null if no result is found for the given ID.
  Future<WordSearchResult?> jadbGetWordById(int id) =>
      getWordByIdWithDbConnection(this, id);

  /// Get a list of words by their IDs.
  ///
  /// IDs for which no result is found are omitted from the returned value.
  Future<Map<int, WordSearchResult>> jadbGetManyWordsByIds(Set<int> ids) =>
      getWordsByIdsWithDbConnection(this, ids);

  /// Search for a word in the database, and return the count of results.
  Future<int?> jadbSearchWordCount(
    String word, {
    SearchMode searchMode = SearchMode.auto,
    bool fuzzyKana = true,
  }) => searchWordCountWithDbConnection(
    this,
    word,
    searchMode: searchMode,
    fuzzyKana: fuzzyKana,
  );

  /// Given a list of radicals, search which kanji contains all
  /// of the radicals, find their other radicals, and return those.
  /// This is used to figure out which remaining combinations of radicals
  /// the user can search for without getting zero results.
  Future<List<RadkfileRadical>> jadbSearchRemainingRadicals(
    List<RadkfileRadical> radicals,
  ) => searchRemainingRadicalsWithDbConnection(this, radicals);

  /// Given a list of radicals, search which kanji contains all
  /// of the radicals, and return those.
  Future<List<String>> jadbSearchKanjiByRadicals(
    List<RadkfileRadical> radicals,
  ) => searchKanjiByRadicalsWithDbConnection(this, radicals);

  /// Retrieve the version information for all datasources in the database.
  Future<DatasourceVersions> jadbGetDatasourceVersions() =>
      getDatasourceVersions(this);
}

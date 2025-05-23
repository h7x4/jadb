import 'package:jadb/_data_ingestion/jmdict/table_names.dart';
import 'package:jadb/search/word_search/word_search.dart';
import 'package:jadb/util/text_filtering.dart';
import 'package:sqflite_common/sqlite_api.dart';

class ScoredEntryId {
  final int entryId;
  final int score;

  const ScoredEntryId(this.entryId, this.score);
}

SearchMode _determineSearchMode(String word) {
  final bool containsKanji = kanjiRegex.hasMatch(word);
  final bool containsAscii = RegExp(r'[A-Za-z]').hasMatch(word);

  if (containsKanji && containsAscii) {
    return SearchMode.MixedKanji;
  } else if (containsKanji) {
    return SearchMode.Kanji;
  } else if (containsAscii) {
    return SearchMode.English;
  } else if (word.contains(hiraganaRegex) || word.contains(katakanaRegex)) {
    return SearchMode.Kana;
  } else {
    return SearchMode.MixedKana;
  }
}

(String, List<Object?>) _kanjiReadingTemplate(
  String tableName,
  String word, {
  int pageSize = 10,
  bool countOnly = false,
}) =>
    (
      '''
        WITH
          fts_results AS (
            SELECT DISTINCT
              "${tableName}FTS"."entryId",
              100
              + (("${tableName}FTS"."reading" = ?) * 50)
              + "JMdict_EntryScore"."score"
              AS "score"
            FROM "${tableName}FTS"
            JOIN "${tableName}" USING ("entryId", "reading")
            JOIN "JMdict_EntryScore" USING ("entryId", "reading")
            WHERE "${tableName}FTS"."reading" MATCH ? || '*'
              AND "JMdict_EntryScore"."type" = '${tableName == JMdictTableNames.kanjiElement ? 'kanji' : 'reading'}'
            ORDER BY
              "JMdict_EntryScore"."score" DESC
            ${!countOnly ? 'LIMIT ?' : ''}
          ),
          non_fts_results AS (
            SELECT DISTINCT
              "${tableName}"."entryId",
              50
              + "JMdict_EntryScore"."score"
              AS "score"
            FROM "${tableName}"
            JOIN "JMdict_EntryScore" USING ("entryId", "reading")
            WHERE "reading" LIKE '%' || ? || '%'
              AND "entryId" NOT IN (SELECT "entryId" FROM "fts_results")
              AND "JMdict_EntryScore"."type" = '${tableName == JMdictTableNames.kanjiElement ? 'kanji' : 'reading'}'
            ORDER BY
              "JMdict_EntryScore"."score" DESC,
              "${tableName}"."entryId" ASC
            ${!countOnly ? 'LIMIT ?' : ''}
          )

        ${countOnly ? 'SELECT COUNT("entryId") AS count' : 'SELECT "entryId", "score"'}
        FROM (
          SELECT * FROM fts_results
          UNION ALL
          SELECT * FROM non_fts_results
        )
      '''
          .trim(),
      [
        word,
        word,
        if (!countOnly) pageSize,
        word,
        if (!countOnly) pageSize,
      ]
    );

Future<List<ScoredEntryId>> fetchEntryIds(
  DatabaseExecutor connection,
  String word,
  SearchMode searchMode,
  int pageSize,
  int? offset,
) async {
  if (searchMode == SearchMode.Auto) {
    searchMode = _determineSearchMode(word);
  }

  assert(
    word.isNotEmpty,
    'Word should not be empty when fetching entry IDs',
  );

  late final List<ScoredEntryId> entryIds;
  switch (searchMode) {
    case SearchMode.Kanji:
      final (query, args) = _kanjiReadingTemplate(
        JMdictTableNames.kanjiElement,
        word,
        pageSize: pageSize,
      );
      entryIds = (await connection.rawQuery(query, args))
          .map((row) => ScoredEntryId(
                row['entryId'] as int,
                row['score'] as int,
              ))
          .toList();
      break;

    case SearchMode.Kana:
      final (query, args) = _kanjiReadingTemplate(
        JMdictTableNames.readingElement,
        word,
        pageSize: pageSize,
      );
      entryIds = (await connection.rawQuery(query, args))
          .map((row) => ScoredEntryId(
                row['entryId'] as int,
                row['score'] as int,
              ))
          .toList();
      break;

    case SearchMode.English:
      entryIds = (await connection.rawQuery(
        '''
        SELECT DISTINCT
          "${JMdictTableNames.sense}"."entryId"
        FROM "${JMdictTableNames.senseGlossary}"
        JOIN "${JMdictTableNames.sense}" USING ("senseId")
        WHERE "${JMdictTableNames.senseGlossary}"."phrase" LIKE ?
        LIMIT ?
        OFFSET ?
      '''
            .trim(),
        [
          '%$word%',
          pageSize,
          offset,
        ],
      ))
          .map((row) => ScoredEntryId(
                row['entryId'] as int,
                0,
              ))
          .toList();
      break;

    case SearchMode.MixedKana:
    case SearchMode.MixedKanji:
    default:
      throw UnimplementedError(
        'Search mode $searchMode is not implemented',
      );
  }
  ;

  return entryIds;
}

Future<int?> fetchEntryIdCount(
  DatabaseExecutor connection,
  String word,
  SearchMode searchMode,
) async {
  if (searchMode == SearchMode.Auto) {
    searchMode = _determineSearchMode(word);
  }

  assert(
    word.isNotEmpty,
    'Word should not be empty when fetching entry IDs',
  );

  late final int? entryIdCount;

  switch (searchMode) {
    case SearchMode.Kanji:
      final (query, args) = _kanjiReadingTemplate(
        JMdictTableNames.kanjiElement,
        word,
        pageSize: 1,
        countOnly: true,
      );
      entryIdCount = (await connection.rawQuery(query, args))
          .firstOrNull?['count'] as int?;
      break;

    case SearchMode.Kana:
      final (query, args) = _kanjiReadingTemplate(
        JMdictTableNames.readingElement,
        word,
        pageSize: 1,
        countOnly: true,
      );
      entryIdCount = (await connection.rawQuery(query, args))
          .firstOrNull?['count'] as int?;
      break;

    case SearchMode.English:
      entryIdCount = (await connection.rawQuery(
        '''
          SELECT COUNT(DISTINCT "${JMdictTableNames.sense}"."entryId") AS "count"
          FROM "${JMdictTableNames.senseGlossary}"
          JOIN "${JMdictTableNames.sense}" USING ("senseId")
          WHERE "${JMdictTableNames.senseGlossary}"."phrase" LIKE ?
        '''
            .trim(),
        [
          '%$word%',
        ],
      ))
          .firstOrNull?['count'] as int?;
      break;

    case SearchMode.MixedKana:
    case SearchMode.MixedKanji:
    default:
      throw UnimplementedError(
        'Search mode $searchMode is not implemented',
      );
  }

  return entryIdCount;
}

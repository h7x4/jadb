import 'package:jadb/_data_ingestion/jmdict/table_names.dart';
import 'package:jadb/_data_ingestion/tanos-jlpt/table_names.dart';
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
  String word,
  int pageSize,
) =>
    (
      '''
        WITH
          fts_results AS (
            SELECT
              "${tableName}FTS"."entryId",
              CASE
                WHEN "${tableName}FTS"."reading" = ? THEN 150
                ELSE 100
              END
              - (substr(COALESCE("${TanosJLPTTableNames.jlptTag}"."jlptLevel", 'N0'), 2) * -5)
              + CASE
                WHEN "${tableName}"."news" = 1
                  OR "${tableName}"."ichi" = 1
                  OR "${tableName}"."spec" = 1
                  OR "${tableName}"."gai" = 1
                  THEN 50
                ELSE 0
              END
              + CASE
                WHEN "${tableName}"."news" = 1 THEN 10
                WHEN "${tableName}"."news" = 2 THEN 5
                ELSE 0
              END
              + CASE
                WHEN "${tableName}"."ichi" = 1 THEN 10
                WHEN "${tableName}"."ichi" = 2 THEN 5
                ELSE 0
              END
              + CASE
                WHEN "${tableName}"."spec" = 1 THEN 10
                WHEN "${tableName}"."spec" = 2 THEN 5
                ELSE 0
              END
              + CASE
                WHEN "${tableName}"."gai" = 1 THEN 10
                WHEN "${tableName}"."gai" = 2 THEN 5
                ELSE 0
              END
              + CASE
                WHEN "${tableName}"."orderNum" = 1 THEN 20
                ELSE 0
              END
              AS "score"
            FROM "${tableName}FTS"
            LEFT JOIN "${TanosJLPTTableNames.jlptTag}" USING ("entryId")
            JOIN "${tableName}" USING ("entryId", "reading")
            WHERE "${tableName}FTS"."reading" MATCH ? || '*'
            ORDER BY "score" DESC
            LIMIT ?
          )

        SELECT *
        FROM "fts_results"
        UNION ALL
        SELECT
          "entryId",
          50
          - (substr(COALESCE("${TanosJLPTTableNames.jlptTag}"."jlptLevel", 'N0'), 2) * -5)
          + CASE
            WHEN "${tableName}"."news" = 1
              OR "${tableName}"."ichi" = 1
              OR "${tableName}"."spec" = 1
              OR "${tableName}"."gai" = 1
              THEN 50
            ELSE 0
          END
          + CASE
            WHEN "${tableName}"."news" = 1 THEN 10
            WHEN "${tableName}"."news" = 2 THEN 5
            ELSE 0
          END
          + CASE
            WHEN "${tableName}"."ichi" = 1 THEN 10
            WHEN "${tableName}"."ichi" = 2 THEN 5
            ELSE 0
          END
          + CASE
            WHEN "${tableName}"."spec" = 1 THEN 10
            WHEN "${tableName}"."spec" = 2 THEN 5
            ELSE 0
          END
          + CASE
            WHEN "${tableName}"."gai" = 1 THEN 10
            WHEN "${tableName}"."gai" = 2 THEN 5
            ELSE 0
          END
          + CASE
            WHEN "orderNum" = 1 THEN 20
            ELSE 0
          END
          AS "score"
        FROM "${tableName}"
        LEFT JOIN "${TanosJLPTTableNames.jlptTag}" USING ("entryId")
        WHERE "reading" LIKE '%' || ? || '%'
          AND "entryId" NOT IN (SELECT "entryId" FROM "fts_results")
        ORDER BY
          "score" DESC,
          "entryId" ASC
        LIMIT ?
      '''
          .trim(),
      [
        word,
        word,
        pageSize,
        word,
        pageSize,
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
        pageSize,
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
        pageSize,
      );
      entryIds = (await connection.rawQuery(query, args))
          .map((row) => ScoredEntryId(
                row['entryId'] as int,
                row['score'] as int,
              ))
          .toList();
      break;

    case SearchMode.English:
      entryIds = (await connection.query(
        JMdictTableNames.senseGlossary,
        columns: ['entryId'],
        where: 'english LIKE ?',
        whereArgs: ['%$word%'],
        limit: pageSize,
        offset: offset,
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

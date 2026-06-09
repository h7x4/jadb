import 'package:jadb/search/word_search/word_search.dart';
import 'package:jadb/table_names/jmdict.dart';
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
    return SearchMode.mixedKanji;
  } else if (containsKanji) {
    return SearchMode.kanji;
  } else if (containsAscii) {
    return SearchMode.english;
  } else if (word.contains(hiraganaRegex) || word.contains(katakanaRegex)) {
    return SearchMode.kana;
  } else {
    return SearchMode.mixedKana;
  }
}

/// FTS reacts to certain characters, so we should filter them out.
String _filterFTSSensitiveCharacters(String word) {
  return word
      .replaceAll('.', '')
      .replaceAll('-', '')
      .replaceAll('*', '')
      .replaceAll('+', '')
      .replaceAll('(', '')
      .replaceAll(')', '')
      .replaceAll('^', '')
      .replaceAll('"', '');
}

(String, List<Object?>) _kanjiReadingTemplate(
  String tableName,
  String word, {
  int? pageSize,
  int? offset,
  bool countOnly = false,
  bool fuzzyKana = true,
}) {
  assert(
    tableName == JMdictTableNames.kanjiElement ||
        tableName == JMdictTableNames.readingElement,
  );
  assert(!countOnly || pageSize == null);
  assert(!countOnly || offset == null);
  assert(pageSize == null || pageSize > 0);
  assert(offset == null || offset >= 0);
  assert(
    offset == null || pageSize != null,
    'Offset should only be used with pageSize set',
  );

  return (
    '''
        WITH
          fts_results AS (
            SELECT DISTINCT
              "$tableName"."entryId",
              100
              + (("$tableName"."reading" = ?1) * 100000)
              ${fuzzyKana ? '+ (("${tableName}FTS"."reading" = normalize_jp(?1)) * 10000)' : ''}
              + (("$tableName"."reading" LIKE ?1 || '%') * 20)
              + (("$tableName"."orderNum" = 0) * 20)
              + COALESCE("JMdict_EntryScore"."score", 0)
              AS "score"
            ${fuzzyKana ? 'FROM "${tableName}FTS" JOIN "$tableName" USING ("elementId")' : 'FROM "$tableName"'}
            LEFT JOIN "JMdict_EntryScore" USING ("elementId")
            ${fuzzyKana ? 'WHERE "${tableName}FTS"."reading" MATCH normalize_jp(?1) || \'*\'' : 'WHERE "$tableName"."reading" LIKE \'?1\' || \'%\''}
          ),
          non_fts_results AS (
            SELECT DISTINCT
              "$tableName"."entryId",
              50
              + (("$tableName"."reading" LIKE '%' || ?1 || '%') * 20)
              + (("$tableName"."orderNum" = 0) * 20)
              + COALESCE("JMdict_EntryScore"."score", 0)
              AS "score"
            FROM "$tableName"
            LEFT JOIN "JMdict_EntryScore" USING ("elementId")
            WHERE "$tableName"."reading" LIKE '%' || ${fuzzyKana ? 'normalize_jp(?1)' : '?1'} || '%'
              AND "$tableName"."entryId" NOT IN (SELECT "entryId" FROM "fts_results")
          )

        SELECT ${countOnly ? 'COUNT(DISTINCT "entryId") AS count' : '"entryId", MAX("score") AS "score"'}
        FROM (
          SELECT * FROM "fts_results"
          UNION
          SELECT * FROM "non_fts_results"
        )
        ${!countOnly ? 'GROUP BY "entryId"' : ''}
        ${!countOnly ? 'ORDER BY "score" DESC, "entryId" ASC' : ''}
        ${pageSize != null ? 'LIMIT ?' : ''}
        ${offset != null ? 'OFFSET ?' : ''}
      '''
        .trim(),
    [_filterFTSSensitiveCharacters(word), ?pageSize, ?offset],
  );
}

Future<List<ScoredEntryId>> _queryKanji(
  DatabaseExecutor connection,
  String word,
  bool fuzzyKana,
  int? pageSize,
  int? offset,
) {
  final (query, args) = _kanjiReadingTemplate(
    JMdictTableNames.kanjiElement,
    word,
    fuzzyKana: fuzzyKana,
    pageSize: pageSize,
    offset: offset,
  );
  return connection
      .rawQuery(query, args)
      .then(
        (result) => result
            .map(
              (row) =>
                  ScoredEntryId(row['entryId'] as int, row['score'] as int),
            )
            .toList(),
      );
}

Future<int> _queryKanjiCount(
  DatabaseExecutor connection,
  String word,
  bool fuzzyKana,
) {
  final (query, args) = _kanjiReadingTemplate(
    JMdictTableNames.kanjiElement,
    word,
    fuzzyKana: fuzzyKana,
    countOnly: true,
  );
  return connection
      .rawQuery(query, args)
      .then((result) => result.firstOrNull?['count'] as int? ?? 0);
}

Future<List<ScoredEntryId>> _queryKana(
  DatabaseExecutor connection,
  String word,
  bool fuzzyKana,
  int? pageSize,
  int? offset,
) {
  final (query, args) = _kanjiReadingTemplate(
    JMdictTableNames.readingElement,
    word,
    fuzzyKana: fuzzyKana,
    pageSize: pageSize,
    offset: offset,
  );
  return connection
      .rawQuery(query, args)
      .then(
        (result) => result
            .map(
              (row) =>
                  ScoredEntryId(row['entryId'] as int, row['score'] as int),
            )
            .toList(),
      );
}

Future<int> _queryKanaCount(
  DatabaseExecutor connection,
  String word,
  bool fuzzyKana,
) {
  final (query, args) = _kanjiReadingTemplate(
    JMdictTableNames.readingElement,
    word,
    fuzzyKana: fuzzyKana,
    countOnly: true,
  );
  return connection
      .rawQuery(query, args)
      .then((result) => result.firstOrNull?['count'] as int? ?? 0);
}

Future<List<ScoredEntryId>> _queryEnglish(
  DatabaseExecutor connection,
  String word,
  int? pageSize,
  int? offset,
) async {
  assert(pageSize == null || pageSize > 0);
  assert(offset == null || offset >= 0);
  assert(
    offset == null || pageSize != null,
    'Offset should only be used with pageSize set',
  );

  final result = await connection.rawQuery(
    '''
    SELECT
      "${JMdictTableNames.sense}"."entryId",
      COALESCE(MAX("JMdict_EntryScore"."score"), 0)
      + (("${JMdictTableNames.senseGlossary}"."phrase" = ?1 AND "${JMdictTableNames.sense}"."orderNum" = 0) * 50)
      + (("${JMdictTableNames.senseGlossary}"."phrase" = ?1 AND "${JMdictTableNames.sense}"."orderNum" = 1) * 30)
      + (("${JMdictTableNames.senseGlossary}"."phrase" = ?1 AND "${JMdictTableNames.sense}"."orderNum" > 1) * 20)
      as "score"
    FROM "${JMdictTableNames.senseGlossary}"
    JOIN "${JMdictTableNames.sense}" USING ("senseId")
    LEFT JOIN "JMdict_EntryScore" USING ("entryId")
    WHERE "${JMdictTableNames.senseGlossary}"."phrase" LIKE ?2
    GROUP BY "${JMdictTableNames.sense}"."entryId"
    ORDER BY
      "score" DESC,
      "${JMdictTableNames.sense}"."entryId" ASC
    ${pageSize != null ? 'LIMIT ?3' : ''}
    ${offset != null ? 'OFFSET ?4' : ''}
  '''
        .trim(),
    [word, '%${word.replaceAll('%', '')}%', ?pageSize, ?offset],
  );

  return result
      .map((row) => ScoredEntryId(row['entryId'] as int, row['score'] as int))
      .toList();
}

Future<int> _queryEnglishCount(DatabaseExecutor connection, String word) async {
  final result = await connection.rawQuery(
    '''
      SELECT
        COUNT(DISTINCT "${JMdictTableNames.sense}"."entryId") AS "count"
      FROM "${JMdictTableNames.senseGlossary}"
      JOIN "${JMdictTableNames.sense}" USING ("senseId")
      WHERE "${JMdictTableNames.senseGlossary}"."phrase" LIKE ?
    '''
        .trim(),
    ['%$word%'],
  );

  return result.first['count'] as int;
}

Future<List<ScoredEntryId>> fetchEntryIds(
  DatabaseExecutor connection,
  String word,
  SearchMode searchMode,
  bool fuzzyKana,
  int? pageSize,
  int? offset,
) async {
  assert(
    word.trim().isNotEmpty,
    'Word should not be empty when fetching entry IDs',
  );

  if (searchMode == SearchMode.auto) {
    searchMode = _determineSearchMode(word);
  }

  late final List<ScoredEntryId> entryIds;
  switch (searchMode) {
    case SearchMode.kanji:
      entryIds = await _queryKanji(
        connection,
        word,
        fuzzyKana,
        pageSize,
        offset,
      );
      break;

    case SearchMode.kana:
      entryIds = await _queryKana(
        connection,
        word,
        fuzzyKana,
        pageSize,
        offset,
      );
      break;

    case SearchMode.english:
      entryIds = await _queryEnglish(connection, word, pageSize, offset);
      break;

    case SearchMode.mixedKana:
    case SearchMode.mixedKanji:
    default:
      throw UnimplementedError('Search mode $searchMode is not implemented');
  }

  return entryIds;
}

Future<int?> fetchEntryIdCount(
  DatabaseExecutor connection,
  String word,
  SearchMode searchMode,
  bool fuzzyKana,
) async {
  if (searchMode == SearchMode.auto) {
    searchMode = _determineSearchMode(word);
  }

  assert(word.isNotEmpty, 'Word should not be empty when fetching entry IDs');

  late final int? entryIdCount;

  switch (searchMode) {
    case SearchMode.kanji:
      entryIdCount = await _queryKanjiCount(connection, word, fuzzyKana);
      break;

    case SearchMode.kana:
      entryIdCount = await _queryKanaCount(connection, word, fuzzyKana);
      break;

    case SearchMode.english:
      entryIdCount = await _queryEnglishCount(connection, word);
      break;

    case SearchMode.mixedKana:
    case SearchMode.mixedKanji:
    default:
      throw UnimplementedError('Search mode $searchMode is not implemented');
  }

  return entryIdCount;
}

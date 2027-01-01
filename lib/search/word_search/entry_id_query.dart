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
    return SearchMode.kanji;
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
      .replaceAll('"', '')
      .replaceAll('＂', '');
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

  final ftsTableName = tableName == JMdictTableNames.kanjiElement
      ? JMdictTableNames.kanjiElementFTS
      : JMdictTableNames.readingElementFTS;

  final args = [_filterFTSSensitiveCharacters(word), ?pageSize, ?offset];

  if (countOnly) {
    return (
      '''
        SELECT COUNT(DISTINCT "rowid" / 100) AS "count"
        FROM "$ftsTableName"
        WHERE "reading" MATCH '"' || split_chars(normalize_jp(?1)) || '"'
        ${fuzzyKana ? '' : '''
          AND (
            SELECT "reading"
            FROM "$tableName"
            WHERE "elementId" = "$ftsTableName"."rowid"
          ) LIKE '%' || ?1 || '%'
        '''}
      ''',
      args,
    );
  }

  return (
    '''
      SELECT
        "entryId",
        MAX(
          CASE
            WHEN "reading" = ?1 THEN 100000
            WHEN normalize_jp("reading") = normalize_jp(?1) THEN 10000
            WHEN normalize_jp("reading") LIKE normalize_jp(?1) || '%' THEN 50
            ELSE 0
          END
          + ("reading" LIKE '%' || ?1 || '%') * 20
          + ("orderNum" = 0) * 20
          + COALESCE("score", 0)
        ) AS "score"
      FROM "$tableName"
      LEFT JOIN "${JMdictTableNames.entryScore}" USING ("elementId", "entryId")
      WHERE "elementId" IN (
        SELECT "rowid"
        FROM "$ftsTableName"
        WHERE "reading" MATCH '"' || split_chars(normalize_jp(?1)) || '"'
      )
      ${fuzzyKana ? '' : '''AND "reading" LIKE '%' || ?1 || '%' '''}
      GROUP BY "entryId"
      ORDER BY "score" DESC, "entryId" ASC
      ${pageSize != null ? 'LIMIT ?' : ''}
      ${offset != null ? 'OFFSET ?' : ''}
    ''',
    args,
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

String _englishFTSPhrase(String word) => '"${word.replaceAll('"', '""')}" *';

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
        "entryId",
        MAX(
          CASE
            WHEN "phrase" <> ?1 THEN 0
            WHEN "${JMdictTableNames.sense}"."orderNum" = 0 THEN 50
            WHEN "${JMdictTableNames.sense}"."orderNum" = 1 THEN 30
            ELSE 20
          END
          + COALESCE("score", 0)
        ) AS "score"
      FROM "${JMdictTableNames.senseGlossary}"
      JOIN "${JMdictTableNames.sense}" USING ("senseId")
      LEFT JOIN "${JMdictTableNames.entryScore}" USING ("entryId")
      WHERE ("senseId", "${JMdictTableNames.senseGlossary}"."orderNum") IN (
        SELECT "rowid" / 100, "rowid" % 100
        FROM "${JMdictTableNames.senseGlossaryFTS}"
        WHERE "phrase" MATCH ?2
      )
      GROUP BY "entryId"
      ORDER BY "score" DESC, "entryId" ASC
      ${pageSize != null ? 'LIMIT ?' : ''}
      ${offset != null ? 'OFFSET ?' : ''}
    ''',
    [word, _englishFTSPhrase(word), ?pageSize, ?offset],
  );

  return result
      .map((row) => ScoredEntryId(row['entryId'] as int, row['score'] as int))
      .toList();
}

Future<int> _queryEnglishCount(DatabaseExecutor connection, String word) async {
  final result = await connection.rawQuery(
    '''
      SELECT COUNT(DISTINCT "rowid" / 10000) AS "count"
      FROM "${JMdictTableNames.senseGlossaryFTS}"
      WHERE "phrase" MATCH ?
    ''',
    [_englishFTSPhrase(word)],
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
    case SearchMode.mixedKanji: // TODO: handle mixed kanji
      entryIds = await _queryKanji(
        connection,
        word,
        fuzzyKana,
        pageSize,
        offset,
      );
      break;

    case SearchMode.kana:
    case SearchMode.mixedKana: // TODO: handle mixed kana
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

    case SearchMode.auto:
      throw StateError('Unreachable, search mode should have been determined before this point');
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
    case SearchMode.mixedKanji: // TODO: handle mixed kanji
      entryIdCount = await _queryKanjiCount(connection, word, fuzzyKana);
      break;

    case SearchMode.kana:
    case SearchMode.mixedKana: // TODO: handle mixed kana
      entryIdCount = await _queryKanaCount(connection, word, fuzzyKana);
      break;

    case SearchMode.english:
      entryIdCount = await _queryEnglishCount(connection, word);
      break;

    case SearchMode.auto:
      throw StateError('Unreachable, search mode should have been determined before this point');
  }

  return entryIdCount;
}

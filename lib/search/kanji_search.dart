import 'package:collection/collection.dart';
import 'package:jadb/models/kanji_search/kanji_search_radical.dart';
import 'package:jadb/models/kanji_search/kanji_search_result.dart';
import 'package:jadb/table_names/kanjidic.dart';
import 'package:jadb/table_names/radkfile.dart';
import 'package:sqflite_common/sqflite.dart';

/// Searches for a kanji character and returns its details, or null if the kanji is not found in the database.
Future<KanjiSearchResult?> searchKanjiWithDbConnection(
  DatabaseExecutor connection,
  String kanji,
) async {
  late final List<Map<String, Object?>> characters;
  final charactersQuery = connection.query(
    KANJIDICTableNames.character,
    where: 'literal = ?',
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> codepoints;
  final codepointsQuery = connection.query(
    KANJIDICTableNames.codepoint,
    where: 'kanji = ?',
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> kunyomis;
  final kunyomisQuery = connection.query(
    KANJIDICTableNames.kunyomi,
    where: 'kanji = ?',
    whereArgs: [kanji],
    orderBy: 'orderNum',
  );

  late final List<Map<String, Object?>> onyomis;
  final onyomisQuery = connection.query(
    KANJIDICTableNames.onyomi,
    where: 'kanji = ?',
    whereArgs: [kanji],
    orderBy: 'orderNum',
  );

  late final List<Map<String, Object?>> meanings;
  final meaningsQuery = connection.query(
    KANJIDICTableNames.meaning,
    where: 'kanji = ? AND language = ?',
    whereArgs: [kanji, 'eng'],
    orderBy: 'orderNum',
  );

  late final List<Map<String, Object?>> nanoris;
  final nanorisQuery = connection.query(
    KANJIDICTableNames.nanori,
    where: 'kanji = ?',
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> dictionaryReferences;
  final dictionaryReferencesQuery = connection.query(
    KANJIDICTableNames.dictionaryReference,
    where: 'kanji = ?',
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> queryCodes;
  final queryCodesQuery = connection.query(
    KANJIDICTableNames.queryCode,
    where: 'kanji = ?',
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> radicals;
  final radicalsQuery = connection.rawQuery(
    '''
      SELECT DISTINCT
        "XREF__KANJIDIC_Radical__RADKFILE"."radicalSymbol" AS "symbol",
        "names"
      FROM "${KANJIDICTableNames.radical}"
      JOIN "XREF__KANJIDIC_Radical__RADKFILE" USING ("radicalId")
      LEFT JOIN (
        SELECT "radicalId", group_concat("name") AS "names"
        FROM "${KANJIDICTableNames.radicalName}"
        GROUP BY "radicalId"
      ) USING ("radicalId")
      WHERE "${KANJIDICTableNames.radical}"."kanji" = ?
    ''',
    [kanji],
  );

  late final List<Map<String, Object?>> parts;
  final partsQuery = connection.query(
    RADKFILETableNames.radkfile,
    where: 'kanji = ?',
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> readings;
  final readingsQuery = connection.query(
    KANJIDICTableNames.reading,
    where: 'kanji = ?',
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> strokeMiscounts;
  final strokeMiscountsQuery = connection.query(
    KANJIDICTableNames.strokeMiscount,
    where: 'kanji = ?',
    whereArgs: [kanji],
  );

  // TODO: add variant data to result
  // late final List<Map<String, Object?>> variants;
  // final variants_query = connection.query(
  //   KANJIDICTableNames.variant,
  //   where: "kanji = ?",
  //   whereArgs: [kanji],
  // );

  // TODO: Search for kunyomi and onyomi usage of the characters
  //       from JMDict. We'll need to fuzzy aquery JMDict_KanjiElement for mathces,
  //       filter JMdict_ReadingElement for kunyomi/onyomi, and then sort the main entry
  //       by JLPT, news frequency, etc.

  await charactersQuery.then((value) => characters = value);

  if (characters.isEmpty) {
    return null;
  }

  await Future.wait({
    codepointsQuery.then((value) => codepoints = value),
    kunyomisQuery.then((value) => kunyomis = value),
    onyomisQuery.then((value) => onyomis = value),
    meaningsQuery.then((value) => meanings = value),
    nanorisQuery.then((value) => nanoris = value),
    dictionaryReferencesQuery.then((value) => dictionaryReferences = value),
    queryCodesQuery.then((value) => queryCodes = value),
    radicalsQuery.then((value) => radicals = value),
    partsQuery.then((value) => parts = value),
    readingsQuery.then((value) => readings = value),
    strokeMiscountsQuery.then((value) => strokeMiscounts = value),
    // variants_query.then((value) => variants = value),
  });

  final entry = characters.first;

  assert(radicals.length <= 1, 'There should be at most one radical per kanji');
  final radical = radicals.isNotEmpty
      ? KanjiSearchRadical(
          symbol: radicals.first['symbol'] as String,
          names: (radicals.first['names'] as String?)?.split(',') ?? [],
          // TODO: add radical form data
          forms: [],
          // TODO: add radical meaning data
          meanings: [],
        )
      : null;

  final alternativeLanguageReadings = readings
      .groupListsBy((item) => item['type'] as String)
      .map(
        (key, value) => MapEntry(
          key,
          value.map((item) => item['reading'] as String).toList(),
        ),
      );

  // TODO: Add `SKIPMisclassification` to the entries
  final queryCodes_ = queryCodes
      .groupListsBy((item) => item['type'] as String)
      .map(
        (key, value) =>
            MapEntry(key, value.map((item) => item['code'] as String).toList()),
      );

  // TODO: Add `volume` and `page` to the entries
  final dictionaryReferences_ = {
    for (final entry in dictionaryReferences)
      entry['type'] as String: entry['ref'] as String,
  };

  final String? jlptLevel = {
    5: 'N5',
    4: 'N4',
    3: 'N3',
    2: 'N2',
    1: 'N1',
  }[entry['jlpt'] as int?];

  return KanjiSearchResult(
    kanji: entry['literal']! as String,
    taughtIn: entry['grade'] as int?,
    jlptLevel: jlptLevel,
    newspaperFrequencyRank: entry['frequency'] as int?,
    strokeCount: entry['strokeCount'] as int,
    meanings: meanings.map((item) => item['meaning'] as String).toList(),
    kunyomi: kunyomis.map((item) => item['yomi'] as String).toList(),
    parts: parts.map((item) => item['radical'] as String).toList(),
    onyomi: onyomis.map((item) => item['yomi'] as String).toList(),
    radical: radical,
    codepoints: {
      for (final codepoint in codepoints)
        codepoint['type'] as String: codepoint['codepoint'] as String,
    },
    nanori: nanoris.map((item) => item['nanori'] as String).toList(),
    alternativeLanguageReadings: alternativeLanguageReadings,
    strokeMiscounts: strokeMiscounts
        .map((item) => item['strokeCount'] as int)
        .toList(),
    queryCodes: queryCodes_,
    dictionaryReferences: dictionaryReferences_,
  );
}

// TODO: Use fewer queries with `IN` clauses to reduce the number of queries

/// Searches for multiple kanji at once, returning a map of kanji to their search results.
Future<Map<String, KanjiSearchResult>> searchManyKanjiWithDbConnection(
  DatabaseExecutor connection,
  Set<String> kanji,
) async {
  if (kanji.isEmpty) {
    return {};
  }

  final results = <String, KanjiSearchResult>{};

  for (final k in kanji) {
    final result = await searchKanjiWithDbConnection(connection, k);
    if (result != null) {
      results[k] = result;
    }
  }

  return results;
}

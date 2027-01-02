import 'package:collection/collection.dart';
import 'package:jadb/models/kanji_search/kanji_search_radical.dart';
import 'package:jadb/models/kanji_search/kanji_search_result.dart';
import 'package:jadb/table_names/kanjidic.dart';
import 'package:jadb/table_names/radkfile.dart';
import 'package:sqflite_common/sqflite.dart';

void _charactersQuery(Batch batch, String kanji) => batch.rawQuery(
  '''
    SELECT
      "${KANJIDICTableNames.character}"."literal",
      "${KANJIDICTableNames.character}"."strokeCount",
      "${KANJIDICTableNames.grade}"."grade",
      "${KANJIDICTableNames.jlpt}"."jlpt",
      "${KANJIDICTableNames.frequency}"."frequency"
    FROM "${KANJIDICTableNames.character}"
    LEFT JOIN "${KANJIDICTableNames.grade}" ON "${KANJIDICTableNames.character}"."literal" = "${KANJIDICTableNames.grade}"."kanji"
    LEFT JOIN "${KANJIDICTableNames.jlpt}" ON "${KANJIDICTableNames.character}"."literal" = "${KANJIDICTableNames.jlpt}"."kanji"
    LEFT JOIN "${KANJIDICTableNames.frequency}" ON "${KANJIDICTableNames.character}"."literal" = "${KANJIDICTableNames.frequency}"."kanji"
    WHERE "literal" = ?
  ''',
  [kanji],
);

void _codepointsQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.codepoint,
  where: 'kanji = ?',
  whereArgs: [kanji],
);

void _kunyomisQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.kunyomi,
  where: 'kanji = ?',
  whereArgs: [kanji],
  orderBy: 'orderNum',
);

void _onyomisQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.onyomi,
  where: 'kanji = ?',
  whereArgs: [kanji],
  orderBy: 'orderNum',
);

void _meaningsQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.meaning,
  where: 'kanji = ? AND language = ?',
  whereArgs: [kanji, 'eng'],
  orderBy: 'orderNum',
);

void _nanorisQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.nanori,
  where: 'kanji = ?',
  whereArgs: [kanji],
);

void _dictionaryReferencesQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.dictionaryReference,
  where: 'kanji = ?',
  whereArgs: [kanji],
);

void _queryCodesQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.queryCode,
  where: 'kanji = ?',
  whereArgs: [kanji],
);

void _radicalsQuery(Batch batch, String kanji) => batch.rawQuery(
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

void _partsQuery(Batch batch, String kanji) => batch.query(
  RADKFILETableNames.radkfile,
  where: 'kanji = ?',
  whereArgs: [kanji],
);

void _readingsQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.reading,
  where: 'kanji = ?',
  whereArgs: [kanji],
);

void _strokeMiscountsQuery(Batch batch, String kanji) => batch.query(
  KANJIDICTableNames.strokeMiscount,
  where: 'kanji = ?',
  whereArgs: [kanji],
);

// Future<List<Map<String, Object?>>> _variantsQuery(
//   DatabaseExecutor connection,
//   String kanji,
// ) => connection.query(
//   KANJIDICTableNames.variant,
//   where: 'kanji = ?',
//   whereArgs: [kanji],
// );

const _queriesPerKanji = 12;

void _addKanjiQueries(Batch batch, String kanji) {
  _charactersQuery(batch, kanji);
  _codepointsQuery(batch, kanji);
  _kunyomisQuery(batch, kanji);
  _onyomisQuery(batch, kanji);
  _meaningsQuery(batch, kanji);
  _nanorisQuery(batch, kanji);
  _dictionaryReferencesQuery(batch, kanji);
  _queryCodesQuery(batch, kanji);
  _radicalsQuery(batch, kanji);
  _partsQuery(batch, kanji);
  _readingsQuery(batch, kanji);
  _strokeMiscountsQuery(batch, kanji);
}

KanjiSearchResult? _regroupKanji(
  List<List<Map<String, Object?>>> queryResults,
) {
  // TODO: add variant data to result

  // TODO: Search for kunyomi and onyomi usage of the characters
  //       from JMDict. We'll need to fuzzy aquery JMDict_KanjiElement for matches,
  //       filter JMdict_ReadingElement for kunyomi/onyomi, and then sort the main entry
  //       by JLPT, news frequency, etc.

  final [
    characters,
    codepoints,
    kunyomis,
    onyomis,
    meanings,
    nanoris,
    dictionaryReferences,
    queryCodes,
    radicals,
    parts,
    readings,
    strokeMiscounts,
  ] = queryResults;

  if (characters.isEmpty) {
    return null;
  }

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

/// Searches for a kanji character and returns its details.
/// Returns null if the kanji is not found.
Future<KanjiSearchResult?> searchKanjiWithDbConnection(
  DatabaseExecutor connection,
  String kanji,
) async => (await searchManyKanjiWithDbConnection(connection, [kanji]))[kanji];

/// Searches for multiple kanji at once, returning a map of kanji to their search results.
Future<Map<String, KanjiSearchResult>> searchManyKanjiWithDbConnection(
  DatabaseExecutor connection,
  Iterable<String> kanji,
) async {
  if (kanji.isEmpty) {
    return {};
  }

  final uniqueKanji = kanji.toSet();

  final batch = connection.batch();
  for (final k in uniqueKanji) {
    _addKanjiQueries(batch, k);
  }
  final queryResults = (await batch.apply()).cast<List<Map<String, Object?>>>();

  final results = queryResults.slices(_queriesPerKanji).map(_regroupKanji);

  return {for (final result in results.nonNulls) result.kanji: result};
}

import 'package:collection/collection.dart';
import 'package:jadb/models/kanji_search/kanji_search_radical.dart';
import 'package:jadb/models/kanji_search/kanji_search_result.dart';
import 'package:sqflite_common/sqflite.dart';

Future<KanjiSearchResult?> searchKanjiWithDbConnection(
  DatabaseExecutor connection,
  String kanji,
) async {
  late final List<Map<String, Object?>> characters;
  final characters_query = connection.query(
    "KANJIDIC_Character",
    where: "KANJIDIC_Character.literal = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> codepoints;
  final codepoints_query = connection.query(
    "KANJIDIC_Codepoint",
    where: "KANJIDIC_Codepoint.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> kunyomis;
  final kunyomis_query = connection.query(
    "KANJIDIC_Kunyomi",
    where: "KANJIDIC_Kunyomi.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> onyomis;
  final onyomis_query = connection.query(
    "KANJIDIC_Onyomi",
    where: "KANJIDIC_Onyomi.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> meanings;
  final meanings_query = connection.query(
    "KANJIDIC_Meaning",
    where: "KANJIDIC_Meaning.kanji = ? AND KANJIDIC_Meaning.language = ?",
    whereArgs: [kanji, 'eng'],
  );

  late final List<Map<String, Object?>> nanoris;
  final nanoris_query = connection.query(
    "KANJIDIC_Nanori",
    where: "KANJIDIC_Nanori.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> dictionary_references;
  final dictionary_references_query = connection.query(
    "KANJIDIC_DictionaryReference",
    where: "KANJIDIC_DictionaryReference.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> query_codes;
  final query_codes_query = connection.query(
    "KANJIDIC_QueryCode",
    where: "KANJIDIC_QueryCode.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> radicals;
  final radicals_query = connection.rawQuery(
    '''
      SELECT DISTINCT
        "XREF__KANJIDIC_Radical__RADKFILE"."radicalSymbol" AS "symbol",
        "names"
      FROM "KANJIDIC_Radical"
      JOIN "XREF__KANJIDIC_Radical__RADKFILE" USING ("radicalId")
      LEFT JOIN (
        SELECT "radicalId", group_concat("name") AS "names"
        FROM "KANJIDIC_RadicalName"
        GROUP BY "radicalId"
      ) USING ("radicalId")
      WHERE "KANJIDIC_Radical"."kanji" = ?
    ''',
    [kanji],
  );

  late final List<Map<String, Object?>> parts;
  final parts_query = connection.query(
    "RADKFILE",
    where: "RADKFILE.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> readings;
  final readings_query = connection.query(
    "KANJIDIC_Reading",
    where: "KANJIDIC_Reading.kanji = ?",
    whereArgs: [kanji],
  );

  late final List<Map<String, Object?>> stroke_miscounts;
  final stroke_miscounts_query = connection.query(
    "KANJIDIC_StrokeMiscount",
    where: "KANJIDIC_StrokeMiscount.kanji = ?",
    whereArgs: [kanji],
  );

  // TODO: add variant data to result
  // late final List<Map<String, Object?>> variants;
  // final variants_query = connection.query(
  //   "KANJIDIC_Variant",
  //   where: "KANJIDIC_Variant.kanji = ?",
  //   whereArgs: [kanji],
  // );

// TODO: Search for kunyomi and onyomi usage of the characters
//       from JMDict. We'll need to fuzzy aquery JMDict_KanjiElement for mathces,
//       filter JMdict_ReadingElement for kunyomi/onyomi, and then sort the main entry
//       by JLPT, news frequency, etc.

  await characters_query.then((value) => characters = value);

  if (characters.isEmpty) {
    return null;
  }

  await Future.wait({
    codepoints_query.then((value) => codepoints = value),
    kunyomis_query.then((value) => kunyomis = value),
    onyomis_query.then((value) => onyomis = value),
    meanings_query.then((value) => meanings = value),
    nanoris_query.then((value) => nanoris = value),
    dictionary_references_query.then((value) => dictionary_references = value),
    query_codes_query.then((value) => query_codes = value),
    radicals_query.then((value) => radicals = value),
    parts_query.then((value) => parts = value),
    readings_query.then((value) => readings = value),
    stroke_miscounts_query.then((value) => stroke_miscounts = value),
    // variants_query.then((value) => variants = value),
  });

  final entry = characters.first;

  assert(radicals.length <= 1, 'There should be at most one radical per kanji');
  final radical = radicals.isNotEmpty
      ? KanjiSearchRadical(
          symbol: radicals.first['symbol'] as String,
          names: (radicals.first['names'] as String).split(','),
          // TODO: add radical form data
          forms: [],
          // TODO: add radical meaning data
          meanings: [],
        )
      : null;

  final alternativeLanguageReadings = readings
      .groupListsBy(
        (item) => item['type'] as String,
      )
      .map(
        (key, value) => MapEntry(
          key,
          value.map((item) => item['reading'] as String).toList(),
        ),
      );

  // TODO: Add `SKIPMisclassification` to the entries
  final queryCodes = query_codes
      .groupListsBy(
        (item) => item['type'] as String,
      )
      .map(
        (key, value) => MapEntry(
          key,
          value.map((item) => item['code'] as String).toList(),
        ),
      );

  // TODO: Add `volume` and `page` to the entries
  final dictionaryReferences = {
        for (final entry in dictionary_references)
          entry['type'] as String: entry['ref'] as String,
      };

  final String? grade = {
    1: 'grade 1',
    2: 'grade 2',
    3: 'grade 3',
    4: 'grade 4',
    5: 'grade 5',
    6: 'grade 6',
    7: 'grade 7',
    8: 'grade 8',
    9: 'grade 9',
    10: 'grade 10',
  }[entry['grade'] as int?];

  final String? jlptLevel = {
    5: 'N5',
    4: 'N4',
    3: 'N3',
    2: 'N2',
    1: 'N1',
  }[entry['jlpt'] as int?];

  return KanjiSearchResult(
    kanji: entry['literal']! as String,
    taughtIn: grade,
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
    strokeMiscounts:
        stroke_miscounts.map((item) => item['strokeCount'] as int).toList(),
    queryCodes: queryCodes,
    dictionaryReferences: dictionaryReferences,
  );
}

import 'package:jadb/table_names/housou_kinshi_yougo.dart';
import 'package:jadb/table_names/jmdict.dart';
import 'package:jadb/table_names/tanos_jlpt.dart';
import 'package:sqflite_common/sqflite.dart';

class LinearWordQueryData {
  final List<Map<String, Object?>> senses;
  final List<Map<String, Object?>> readingElements;
  final List<Map<String, Object?>> kanjiElements;
  final List<Map<String, Object?>> jlptTags;
  final List<Map<String, Object?>> housouKinshiYougo;
  final List<Map<String, Object?>> commonEntries;
  final List<Map<String, Object?>> entryInfos;
  final List<Map<String, Object?>> entryLanguageSources;
  final List<Map<String, Object?>> senseAntonyms;
  final List<Map<String, Object?>> senseDialects;
  final List<Map<String, Object?>> senseFields;
  final List<Map<String, Object?>> senseGlossaries;
  final List<Map<String, Object?>> senseInfos;
  final List<Map<String, Object?>> senseMiscs;
  final List<Map<String, Object?>> sensePOSs;
  final List<Map<String, Object?>> senseRestrictedToKanjis;
  final List<Map<String, Object?>> senseRestrictedToReadings;
  final List<Map<String, Object?>> senseSeeAlsos;
  final List<Map<String, Object?>> senseSynonyms;
  final List<Map<String, Object?>> exampleSentences;
  final List<Map<String, Object?>> readingElementInfos;
  final List<Map<String, Object?>> readingElementRestrictions;
  final List<Map<String, Object?>> kanjiElementInfos;
  final List<Map<String, Object?>> housouKinshiYougoSenses;
  final List<Map<String, Object?>> housouKinshiYougoReplacements;

  final LinearWordQueryData? senseAntonymData;
  final LinearWordQueryData? senseSeeAlsoData;
  final LinearWordQueryData? senseSynonymData;

  const LinearWordQueryData({
    required this.senses,
    required this.readingElements,
    required this.kanjiElements,
    required this.jlptTags,
    required this.housouKinshiYougo,
    required this.commonEntries,
    required this.entryInfos,
    required this.entryLanguageSources,
    required this.senseAntonyms,
    required this.senseDialects,
    required this.senseFields,
    required this.senseGlossaries,
    required this.senseInfos,
    required this.senseMiscs,
    required this.sensePOSs,
    required this.senseRestrictedToKanjis,
    required this.senseRestrictedToReadings,
    required this.senseSeeAlsos,
    required this.senseSynonyms,
    required this.exampleSentences,
    required this.readingElementInfos,
    required this.readingElementRestrictions,
    required this.kanjiElementInfos,
    required this.housouKinshiYougoSenses,
    required this.housouKinshiYougoReplacements,
    required this.senseAntonymData,
    required this.senseSeeAlsoData,
    required this.senseSynonymData,
  });
}

void _sensesQuery(Batch batch, List<int> entryIds) => batch.query(
  JMdictTableNames.sense,
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
);

void _readingelementsQuery(Batch batch, List<int> entryIds) => batch.query(
  JMdictTableNames.readingElement,
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
  orderBy: 'elementId',
);

void _kanjielementsQuery(Batch batch, List<int> entryIds) => batch.query(
  JMdictTableNames.kanjiElement,
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
  orderBy: 'elementId',
);

void _jlpttagsQuery(Batch batch, List<int> entryIds) => batch.query(
  TanosJLPTTableNames.jlptTag,
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
);

void _housoukinshiyougoQuery(Batch batch, List<int> entryIds) => batch.query(
  HousouKinshiYougoTableNames.word,
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
  orderBy: 'wordId',
);

void _commonentriesQuery(Batch batch, List<int> entryIds) => batch.query(
  'JMdict_EntryCommon',
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
);

void _entryinfosQuery(Batch batch, List<int> entryIds) => batch.query(
  JMdictTableNames.entryInfo,
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
);

void _entrylanguagesourcesQuery(Batch batch, List<int> entryIds) => batch.query(
  JMdictTableNames.entryLanguageSource,
  where: 'entryId IN (${List.filled(entryIds.length, '?').join(',')})',
  whereArgs: entryIds,
);

// Sense queries

void _sensexrefsQuery(
  Batch batch,
  List<int> senseIds, {
  required String table,
  required String xrefSenseColumn,
}) => batch.rawQuery(
  """
      SELECT
        "$table"."senseId",
        "$table"."xrefEntryId",
        "$table"."$xrefSenseColumn" AS "xrefSense",
        "JMdict_BaseAndFurigana"."base",
        "JMdict_BaseAndFurigana"."furigana"
      FROM "$table"
      JOIN "JMdict_BaseAndFurigana"
        ON "$table"."xrefEntryId" = "JMdict_BaseAndFurigana"."entryId"
      WHERE
        "senseId" IN (${List.filled(senseIds.length, '?').join(',')})
        AND "JMdict_BaseAndFurigana"."isFirst"
      ORDER BY
        "$table"."senseId",
        "$table"."xrefEntryId",
        "$table"."$xrefSenseColumn"
  """,
  [...senseIds],
);

void _sensedialectsQuery(Batch batch, List<int> senseIds) => batch.query(
  JMdictTableNames.senseDialect,
  where: 'senseId IN (${List.filled(senseIds.length, '?').join(',')})',
  whereArgs: senseIds,
);

void _sensefieldsQuery(Batch batch, List<int> senseIds) => batch.query(
  JMdictTableNames.senseField,
  where: 'senseId IN (${List.filled(senseIds.length, '?').join(',')})',
  whereArgs: senseIds,
);

void _senseglossariesQuery(Batch batch, List<int> senseIds) => batch.query(
  JMdictTableNames.senseGlossary,
  where: 'senseId IN (${List.filled(senseIds.length, '?').join(',')})',
  whereArgs: senseIds,
  orderBy: 'senseId, orderNum',
);

void _senseinfosQuery(Batch batch, List<int> senseIds) => batch.query(
  JMdictTableNames.senseInfo,
  where: 'senseId IN (${List.filled(senseIds.length, '?').join(',')})',
  whereArgs: senseIds,
);

void _sensemiscsQuery(Batch batch, List<int> senseIds) => batch.query(
  JMdictTableNames.senseMisc,
  where: 'senseId IN (${List.filled(senseIds.length, '?').join(',')})',
  whereArgs: senseIds,
);

void _sensepossQuery(Batch batch, List<int> senseIds) => batch.query(
  JMdictTableNames.sensePOS,
  where: 'senseId IN (${List.filled(senseIds.length, '?').join(',')})',
  whereArgs: senseIds,
);

void _senserestrictedtokanjisQuery(Batch batch, List<int> senseIds) =>
    batch.rawQuery(
      """
      SELECT
        "${JMdictTableNames.senseRestrictedToKanji}".senseId,
        "${JMdictTableNames.senseRestrictedToKanji}".kanjiElementId,
        "${JMdictTableNames.kanjiElement}".reading
      FROM "${JMdictTableNames.senseRestrictedToKanji}"
      JOIN "${JMdictTableNames.kanjiElement}"
        ON "${JMdictTableNames.senseRestrictedToKanji}"."kanjiElementId" = "${JMdictTableNames.kanjiElement}"."elementId"
      WHERE
        "senseId" IN (${List.filled(senseIds.length, '?').join(',')})
      ORDER BY
        "${JMdictTableNames.senseRestrictedToKanji}"."senseId",
        "${JMdictTableNames.senseRestrictedToKanji}"."kanjiElementId"
  """,
      [...senseIds],
    );

void _senserestrictedtoreadingsQuery(Batch batch, List<int> senseIds) =>
    batch.rawQuery(
      """
      SELECT
        "${JMdictTableNames.senseRestrictedToReading}".senseId,
        "${JMdictTableNames.senseRestrictedToReading}".readingElementId,
        "${JMdictTableNames.readingElement}".reading
      FROM "${JMdictTableNames.senseRestrictedToReading}"
      JOIN "${JMdictTableNames.readingElement}"
        ON "${JMdictTableNames.senseRestrictedToReading}"."readingElementId" = "${JMdictTableNames.readingElement}"."elementId"
      WHERE
        "senseId" IN (${List.filled(senseIds.length, '?').join(',')})
      ORDER BY
        "${JMdictTableNames.senseRestrictedToReading}"."senseId",
        "${JMdictTableNames.senseRestrictedToReading}"."readingElementId"
  """,
      [...senseIds],
    );

void _examplesentencesQuery(Batch batch, List<int> senseIds) => batch.query(
  'JMdict_ExampleSentence',
  where: 'senseId IN (${List.filled(senseIds.length, '?').join(',')})',
  whereArgs: senseIds,
);

// Reading/kanji elements queries

void _readingelementinfosQuery(Batch batch, List<int> readingIds) =>
    batch.query(
      JMdictTableNames.readingInfo,
      where:
          '(elementId) IN (${List.filled(readingIds.length, '?').join(',')})',
      whereArgs: readingIds,
    );

void _readingelementrestrictionsQuery(Batch batch, List<int> readingIds) =>
    batch.query(
      JMdictTableNames.readingRestriction,
      where:
          '(elementId) IN (${List.filled(readingIds.length, '?').join(',')})',
      whereArgs: readingIds,
    );

void _kanjielementinfosQuery(Batch batch, List<int> kanjiIds) => batch.query(
  JMdictTableNames.kanjiInfo,
  where: '(elementId) IN (${List.filled(kanjiIds.length, '?').join(',')})',
  whereArgs: kanjiIds,
);

// Housou kinshi yougo queries

void _housoukinshiyougosensesQuery(Batch batch, List<int> wordIds) =>
    batch.query(
      HousouKinshiYougoTableNames.wordSense,
      where: 'wordId IN (${List.filled(wordIds.length, '?').join(',')})',
      whereArgs: wordIds,
      orderBy: 'wordId, senseId',
    );

void _housoukinshiyougoreplacementsQuery(Batch batch, List<int> wordIds) =>
    batch.query(
      HousouKinshiYougoTableNames.replacement,
      where: 'wordId IN (${List.filled(wordIds.length, '?').join(',')})',
      whereArgs: wordIds,
      orderBy: 'wordId, orderNum',
    );

// Xref queries

Future<LinearWordQueryData?> _xrefdataQuery(
  DatabaseExecutor connection,
  List<Map<String, Object?>> xrefs,
) async => xrefs.isEmpty
    ? null
    : fetchLinearWordQueryData(
        connection,
        xrefs.map((xref) => xref['xrefEntryId'] as int).toList(),
        fetchXrefData: false,
      );

// Full query

Future<List<List<Map<String, Object?>>>> _runBatch(
  DatabaseExecutor connection,
  void Function(Batch batch) addQueries,
) async {
  final batch = connection.batch();
  addQueries(batch);
  final results = await batch.apply();
  return results.cast<List<Map<String, Object?>>>();
}

Future<LinearWordQueryData> fetchLinearWordQueryData(
  DatabaseExecutor connection,
  List<int> entryIds, {
  bool fetchXrefData = true,
}) async {
  final [
    senses,
    readingElements,
    kanjiElements,
    jlptTags,
    housouKinshiYougo,
    commonEntries,
    entryInfos,
    entryLanguageSources,
  ] = await _runBatch(connection, (batch) {
    _sensesQuery(batch, entryIds);
    _readingelementsQuery(batch, entryIds);
    _kanjielementsQuery(batch, entryIds);
    _jlpttagsQuery(batch, entryIds);
    _housoukinshiyougoQuery(batch, entryIds);
    _commonentriesQuery(batch, entryIds);
    _entryinfosQuery(batch, entryIds);
    _entrylanguagesourcesQuery(batch, entryIds);
  });

  final senseIds = senses.map((sense) => sense['senseId'] as int).toList();

  final readingIds = readingElements
      .map((element) => element['elementId'] as int)
      .toList();

  final kanjiIds = kanjiElements
      .map((element) => element['elementId'] as int)
      .toList();

  final housouKinshiYougoWordIds = housouKinshiYougo
      .map((word) => word['wordId'] as int)
      .toList();

  final [
    senseAntonyms,
    senseSeeAlsos,
    senseSynonyms,
    senseDialects,
    senseFields,
    senseGlossaries,
    senseInfos,
    senseMiscs,
    sensePOSs,
    senseRestrictedToKanjis,
    senseRestrictedToReadings,
    exampleSentences,
    readingElementInfos,
    readingElementRestrictions,
    kanjiElementInfos,
    housouKinshiYougoSenses,
    housouKinshiYougoReplacements,
  ] = await _runBatch(connection, (batch) {
    _sensexrefsQuery(
      batch,
      senseIds,
      table: JMdictTableNames.senseAntonyms,
      xrefSenseColumn: 'antonymSense',
    );
    _sensexrefsQuery(
      batch,
      senseIds,
      table: JMdictTableNames.senseSeeAlso,
      xrefSenseColumn: 'seeAlsoSense',
    );
    _sensexrefsQuery(
      batch,
      senseIds,
      table: JMdictTableNames.senseSynonyms,
      xrefSenseColumn: 'synonymSense',
    );
    _sensedialectsQuery(batch, senseIds);
    _sensefieldsQuery(batch, senseIds);
    _senseglossariesQuery(batch, senseIds);
    _senseinfosQuery(batch, senseIds);
    _sensemiscsQuery(batch, senseIds);
    _sensepossQuery(batch, senseIds);
    _senserestrictedtokanjisQuery(batch, senseIds);
    _senserestrictedtoreadingsQuery(batch, senseIds);
    _examplesentencesQuery(batch, senseIds);
    _readingelementinfosQuery(batch, readingIds);
    _readingelementrestrictionsQuery(batch, readingIds);
    _kanjielementinfosQuery(batch, kanjiIds);
    _housoukinshiyougosensesQuery(batch, housouKinshiYougoWordIds);
    _housoukinshiyougoreplacementsQuery(batch, housouKinshiYougoWordIds);
  });

  final [senseAntonymData, senseSeeAlsoData, senseSynonymData] = fetchXrefData
      ? await Future.wait([
          _xrefdataQuery(connection, senseAntonyms),
          _xrefdataQuery(connection, senseSeeAlsos),
          _xrefdataQuery(connection, senseSynonyms),
        ])
      : const <LinearWordQueryData?>[null, null, null];

  return LinearWordQueryData(
    senses: senses,
    readingElements: readingElements,
    kanjiElements: kanjiElements,
    jlptTags: jlptTags,
    housouKinshiYougo: housouKinshiYougo,
    commonEntries: commonEntries,
    entryInfos: entryInfos,
    entryLanguageSources: entryLanguageSources,
    senseAntonyms: senseAntonyms,
    senseDialects: senseDialects,
    senseFields: senseFields,
    senseGlossaries: senseGlossaries,
    senseInfos: senseInfos,
    senseMiscs: senseMiscs,
    sensePOSs: sensePOSs,
    senseRestrictedToKanjis: senseRestrictedToKanjis,
    senseRestrictedToReadings: senseRestrictedToReadings,
    senseSeeAlsos: senseSeeAlsos,
    senseSynonyms: senseSynonyms,
    exampleSentences: exampleSentences,
    readingElementInfos: readingElementInfos,
    readingElementRestrictions: readingElementRestrictions,
    kanjiElementInfos: kanjiElementInfos,
    housouKinshiYougoSenses: housouKinshiYougoSenses,
    housouKinshiYougoReplacements: housouKinshiYougoReplacements,
    senseAntonymData: senseAntonymData,
    senseSeeAlsoData: senseSeeAlsoData,
    senseSynonymData: senseSynonymData,
  );
}

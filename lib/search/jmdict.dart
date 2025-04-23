import 'package:jadb/models/jmdict/word_search_result.dart';
import 'package:sqflite_common/sqlite_api.dart';

// TODO: Support globs

// TODO: Support tags

// TODO: Prefer original kana type when sorting results

// TODO: Support mixing kana and romaji

Future<List<WordSearchResult>?> searchWordWithDbConnection(
  DatabaseExecutor connection,
  String word, {
  bool isKana = true,
}) async {
  if (word.isEmpty) {
    return null;
  }

  late final List<int> matches;
  if (isKana) {
    matches = (await connection.query(
      'JMdict_EntryByKana',
      where: 'kana LIKE ?',
      whereArgs: ['%$word%'],
    ))
        .map((row) => row['entryId'] as int)
        .toList();
  } else {
    matches = (await connection.query(
      'JMdict_EntryByEnglish',
      where: 'english LIKE ?',
      whereArgs: ['%$word%'],
    ))
        .map((row) => row['entryId'] as int)
        .toList();
  }

  if (matches.isEmpty) {
    return [];
  }

  late final List<int> senseIds;
  final Future<List<int>> senseIds_query = connection
      .query(
        'JMdict_Sense',
        where: 'entryId IN (${matches.join(',')})',
      )
      .then((rows) => rows.map((row) => row['id'] as int).toList());

  late final List<Map<String, Object?>> readingElements;
  final Future<List<Map<String, Object?>>> readingElements_query =
      connection.query(
    'JMdict_ReadingElement',
    where: 'entryId IN (${matches.join(',')})',
  );

  late final List<Map<String, Object?>> kanjiElements;
  final Future<List<Map<String, Object?>>> kanjiElements_query =
      connection.query(
    'JMdict_KanjiElement',
    where: 'entryId IN (${matches.join(',')})',
  );

  await Future.wait([
    senseIds_query.then((value) => senseIds = value),
    readingElements_query.then((value) => readingElements = value),
    kanjiElements_query.then((value) => kanjiElements = value),
  ]);

  print(senseIds);
  print(readingElements);
  print(kanjiElements);

  // Sense queries

  late final List<Map<String, Object?>> senseAntonyms;
  final Future<List<Map<String, Object?>>> senseAntonyms_query =
      connection.query(
    'JMdict_SenseAntonym',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseDialects;
  final Future<List<Map<String, Object?>>> senseDialects_query =
      connection.query(
    'JMdict_SenseDialect',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseFields;
  final Future<List<Map<String, Object?>>> senseFields_query = connection.query(
    'JMdict_SenseField',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseGlossaries;
  final Future<List<Map<String, Object?>>> senseGlossaries_query =
      connection.query(
    'JMdict_SenseGlossary',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseInfos;
  final Future<List<Map<String, Object?>>> senseInfos_query = connection.query(
    'JMdict_SenseInfo',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseLanguageSources;
  final Future<List<Map<String, Object?>>> senseLanguageSources_query =
      connection.query(
    'JMdict_SenseLanguageSource',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseMiscs;
  final Future<List<Map<String, Object?>>> senseMiscs_query = connection.query(
    'JMdict_SenseMisc',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> sensePOSs;
  final Future<List<Map<String, Object?>>> sensePOSs_query = connection.query(
    'JMdict_SensePOS',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseRestrictedToKanjis;
  final Future<List<Map<String, Object?>>> senseRestrictedToKanjis_query =
      connection.query(
    'JMdict_SenseRestrictedToKanji',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseRestrictedToReadings;
  final Future<List<Map<String, Object?>>> senseRestrictedToReadings_query =
      connection.query(
    'JMdict_SenseRestrictedToReading',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> senseSeeAlsos;
  final Future<List<Map<String, Object?>>> senseSeeAlsos_query =
      connection.query(
    'JMdict_SenseSeeAlso',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  late final List<Map<String, Object?>> exampleSentences;
  final Future<List<Map<String, Object?>>> exampleSentences_query =
      connection.query(
    'JMdict_ExampleSentence',
    where: 'entryId IN (${senseIds.join(',')})',
  );

  // Reading queries

  final readingIds = readingElements
      .map((element) =>
          (element['entryId'] as int, element['reading'] as String))
      .toList();

  late final List<Map<String, Object?>> readingElementInfos;
  final Future<List<Map<String, Object?>>> readingElementInfos_query =
      connection.query(
    'JMdict_ReadingElementInfo',
    where: 'entryId IN (${readingIds.join(',')})',
  );

  late final List<Map<String, Object?>> readingElementRestrictions;
  final Future<List<Map<String, Object?>>> readingElementRestrictions_query =
      connection.query(
    'JMdict_ReadingElementRestriction',
    where: 'entryId IN (${readingIds.join(',')})',
  );

  // Kanji queries

  final kanjiIds = kanjiElements
      .map((element) =>
          (element['entryId'] as int, element['reading'] as String))
      .toList();

  late final List<Map<String, Object?>> kanjiElementInfos;
  final Future<List<Map<String, Object?>>> kanjiElementInfos_query =
      connection.query(
    'JMdict_KanjiElementInfo',
    where: 'entryId IN (${kanjiIds.join(',')})',
  );

  await Future.wait([
    senseAntonyms_query.then((value) => senseAntonyms = value),
    senseDialects_query.then((value) => senseDialects = value),
    senseFields_query.then((value) => senseFields = value),
    senseGlossaries_query.then((value) => senseGlossaries = value),
    senseInfos_query.then((value) => senseInfos = value),
    senseLanguageSources_query.then((value) => senseLanguageSources = value),
    senseMiscs_query.then((value) => senseMiscs = value),
    sensePOSs_query.then((value) => sensePOSs = value),
    senseRestrictedToKanjis_query
        .then((value) => senseRestrictedToKanjis = value),
    senseRestrictedToReadings_query
        .then((value) => senseRestrictedToReadings = value),
    senseSeeAlsos_query.then((value) => senseSeeAlsos = value),
    exampleSentences_query.then((value) => exampleSentences = value),
    readingElementInfos_query.then((value) => readingElementInfos = value),
    readingElementRestrictions_query
        .then((value) => readingElementRestrictions = value),
    kanjiElementInfos_query.then((value) => kanjiElementInfos = value),
  ]);

  throw UnimplementedError();
}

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
        .map((row) => row['id'] as int)
        .toList();
  } else {
    matches = (await connection.query(
      'JMdict_EntryByEnglish',
      where: 'english LIKE ?',
      whereArgs: ['%$word%'],
    ))
        .map((row) => row['id'] as int)
        .toList();
  }

  if (matches.isEmpty) {
    return [];
  }

  late final List<int> senseIds;
  final Future<List<int>> senseIds_query = connection
      .query(
        'JMdict_Sense',
        where: 'id IN (${matches.join(',')})',
      )
      .then((rows) => rows.map((row) => row['id'] as int).toList());

  late final List<Map<String, Object?>> readingElements;
  final Future<List<Map<String, Object?>>> readingElements_query =
      connection.query(
    'JMdict_ReadingElement',
    where: 'entry_id IN (${matches.join(',')})',
  );

  late final List<Map<String, Object?>> kanjiElements;
  final Future<List<Map<String, Object?>>> kanjiElements_query =
      connection.query(
    'JMdict_KanjiElement',
    where: 'entry_id IN (${matches.join(',')})',
  );

  Future.wait([
    senseIds_query.then((value) => senseIds = value),
    readingElements_query.then((value) => readingElements = value),
    kanjiElements_query.then((value) => kanjiElements = value),
  ]);

  print(senseIds);
  print(readingElements);
  print(kanjiElements);

  // JMdict_EntryByEnglish
  // JMdict_EntryByKana
  //
  // JMdict_ExampleSentence
  // JMdict_InfoDialect
  // JMdict_InfoField
  // JMdict_InfoKanji
  // JMdict_InfoMisc
  // JMdict_InfoPOS
  // JMdict_InfoReading
  // JMdict_KanjiElement
  // JMdict_KanjiElementInfo
  // JMdict_ReadingElement
  // JMdict_ReadingElementInfo
  // JMdict_ReadingElementRestriction
  // JMdict_Sense
  // JMdict_SenseAntonym
  // JMdict_SenseDialect
  // JMdict_SenseField
  // JMdict_SenseGlossary
  // JMdict_SenseInfo
  // JMdict_SenseLanguageSource
  // JMdict_SenseMisc
  // JMdict_SensePOS
  // JMdict_SenseRestrictedToKanji
  // JMdict_SenseRestrictedToReading
  // JMdict_SenseSeeAlso

  throw UnimplementedError();
}

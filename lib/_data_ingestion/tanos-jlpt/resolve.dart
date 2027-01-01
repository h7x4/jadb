import 'package:jadb/_data_ingestion/tanos-jlpt/objects.dart';
import 'package:jadb/_data_ingestion/tanos-jlpt/overrides.dart';
import 'package:jadb/table_names/jmdict.dart';
import 'package:sqflite_common/sqlite_api.dart';

Future<Set<int>> _findReadingCandidates(JLPTRankedWord word, Database db) => db
    .query(
      JMdictTableNames.readingElement,
      columns: ['entryId'],
      where:
          '"reading" IN (${List.filled(word.readings.length, '?').join(',')})',
      whereArgs: [...word.readings],
    )
    .then((rows) => rows.map((row) => row['entryId'] as int).toSet());

Future<Set<int>> _findKanjiCandidates(JLPTRankedWord word, Database db) => db
    .query(
      JMdictTableNames.kanjiElement,
      columns: ['entryId'],
      where: '"reading" IN (${List.filled(word.kanji.length, '?').join(',')})',
      whereArgs: [...word.kanji],
    )
    .then((rows) => rows.map((row) => row['entryId'] as int).toSet());

Future<List<(int, String)>> _findSenseCandidates(
  JLPTRankedWord word,
  Database db,
) => db
    .rawQuery(
      'SELECT entryId, phrase '
      'FROM "${JMdictTableNames.senseGlossary}" '
      'JOIN "${JMdictTableNames.sense}" USING (senseId)'
      'WHERE phrase IN (${List.filled(word.meanings.length, '?').join(',')})',
      [...word.meanings],
    )
    .then(
      (rows) => rows
          .map((row) => (row['entryId'] as int, row['phrase'] as String))
          .toList(),
    );

Future<int> _findMatchingEntry(JLPTRankedWord word, Database db) async {
  final Set<int> readingCandidates = await _findReadingCandidates(word, db);

  Set<int> entryIds;

  if (word.kanji.isNotEmpty) {
    final Set<int> kanjiCandidates = await _findKanjiCandidates(word, db);

    entryIds = readingCandidates.intersection(kanjiCandidates);

    if (entryIds.isEmpty) {
      print('No entry found, trying to combine with senses');

      final List<(int, String)> senseCandidates = await _findSenseCandidates(
        word,
        db,
      );

      entryIds = readingCandidates
          .where(
            (readingId) =>
                senseCandidates.any((sense) => sense.$1 == readingId),
          )
          .toSet();
    }
  } else {
    entryIds = readingCandidates;
  }

  if (entryIds.length > 1) {
    throw Exception('Multiple entries found for ${word.toString()}: $entryIds');
  } else if (entryIds.isEmpty) {
    throw Exception('No entry found for ${word.toString()}');
  }

  return entryIds.first;
}

Future<Set<int>> findEntries(
  JLPTRankedWord word,
  Database db, {
  bool useOverrides = true,
}) async {
  if (!useOverrides) {
    return {await _findMatchingEntry(word, db)};
  }

  final keys = [
    for (final kanji in word.kanji.isEmpty ? [null] : word.kanji)
      for (final reading in word.readings) (kanji, reading),
  ];

  final overrideKeys = keys.where(tanosJLPTOverrides.containsKey);

  return {
    if (overrideKeys.isEmpty)
      await _findMatchingEntry(word, db)
    else
      ...overrideKeys.map((key) => tanosJLPTOverrides[key]).whereType<int>(),
    ...keys.map((key) => tanosJLPTAdditionalEntries[key]).whereType<int>(),
  };
}

Future<Map<String, Set<int>>> resolveAllEntries(
  List<JLPTRankedWord> words,
  Database db,
) async {
  final Map<String, Set<int>> result = {
    'N5': {},
    'N4': {},
    'N3': {},
    'N2': {},
    'N1': {},
  };
  final List<String> errors = [];

  for (final word in words) {
    try {
      result[word.jlptLevel]!.addAll(await findEntries(word, db));
    } catch (e) {
      errors.add('$e');
    }
  }

  if (errors.isNotEmpty) {
    throw Exception(
      'Could not resolve ${errors.length} words:\n'
      '${errors.map((e) => '  - $e').join('\n')}',
    );
  }

  return result;
}

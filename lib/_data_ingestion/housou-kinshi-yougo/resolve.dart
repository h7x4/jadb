import 'package:jadb/_data_ingestion/housou-kinshi-yougo/objects.dart';
import 'package:jadb/_data_ingestion/housou-kinshi-yougo/overrides.dart';
import 'package:jadb/table_names/jmdict.dart';
import 'package:sqflite_common/sqlite_api.dart';

Future<List<int>> _findExactMatches(
  HousouKinshiYougoWord word,
  DatabaseExecutor db,
) => db
    .rawQuery(
      '''
        SELECT DISTINCT "entryId"
        FROM "${JMdictTableNames.kanjiElement}"
        JOIN "${JMdictTableNames.readingElement}" USING ("entryId")
        WHERE "${JMdictTableNames.kanjiElement}"."reading" = ?
          AND normalize_jp("${JMdictTableNames.readingElement}"."reading") = normalize_jp(?)
      ''',
      [word.word, word.reading],
    )
    .then((rows) => rows.map((row) => row['entryId'] as int).toList());

Future<bool> _matchExists(JMdictMatch match, DatabaseExecutor db) async {
  final senses = await db.query(
    JMdictTableNames.sense,
    columns: ['orderNum'],
    where: '"entryId" = ?',
    whereArgs: [match.entryId],
  );
  return senses.isNotEmpty &&
      senses.map((row) => row['orderNum']).toSet().containsAll(match.senses);
}

Future<List<ResolvedHousouKinshiYougoItem>> resolveHousouKinshiYougoItems(
  List<HousouKinshiYougoItem> items,
  DatabaseExecutor db, {
  Map<(String, String), JMdictMatch?> overrides = housouKinshiYougoOverrides,
}) async {
  final List<ResolvedHousouKinshiYougoItem> result = [];
  final List<String> errors = [];

  for (final item in items) {
    final HousouKinshiYougoWord(:word, :reading) = item.word;

    final JMdictMatch? match;
    if (overrides.containsKey((word, reading))) {
      match = overrides[(word, reading)];
      if (match != null && !await _matchExists(match, db)) {
        errors.add(
          '${item.word}: override points to missing entry or sense '
          '${match.entryId} ${match.senses}',
        );
        continue;
      }
    } else {
      final entryIds = await _findExactMatches(item.word, db);
      if (entryIds.length != 1) {
        errors.add('${item.word}: expected 1 exact match, found $entryIds');
        continue;
      }
      match = JMdictMatch(entryIds.single);
    }

    final List<int?> replacementEntryIds = [];
    for (final replacement in item.replacements) {
      final entryIds = await _findExactMatches(replacement, db);
      replacementEntryIds.add(entryIds.length == 1 ? entryIds.single : null);
    }

    result.add(
      ResolvedHousouKinshiYougoItem(
        item: item,
        match: match,
        replacementEntryIds: replacementEntryIds,
      ),
    );
  }

  if (errors.isNotEmpty) {
    throw Exception(
      'Could not resolve ${errors.length} words, please update the overrides:\n'
      '${errors.map((e) => '  - $e').join('\n')}',
    );
  }

  return result;
}

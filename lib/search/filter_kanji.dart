import 'package:jadb/table_names/kanjidic.dart';
import 'package:sqflite_common/sqflite.dart';

/// Filters a list of kanji characters, returning only those that exist in the database.
///
/// If [deduplicate] is true, the returned list will deduplicate the input kanji list before returning the filtered results.
Future<List<String>> filterKanjiWithDbConnection(
  DatabaseExecutor connection,
  Iterable<String> kanji,
  bool deduplicate,
) async {
  final Set<String> filteredKanji = await connection
      .rawQuery('''
      SELECT "literal"
      FROM "${KANJIDICTableNames.character}"
      WHERE "literal" IN (${kanji.map((_) => '?').join(',')})
    ''', kanji.toList())
      .then((value) => value.map((e) => e['literal'] as String).toSet());

  if (deduplicate) {
    final List<String> result = [];
    final Set<String> seen = {};
    for (final k in kanji) {
      if (filteredKanji.contains(k) && !seen.contains(k)) {
        result.add(k);
        seen.add(k);
      }
    }
    return result;
  } else {
    return kanji.where((k) => filteredKanji.contains(k)).toList();
  }
}

import 'package:jadb/table_names/kanjidic.dart';
import 'package:sqflite_common/sqflite.dart';

/// Filters a list of kanji characters, returning only those that exist in the database.
///
/// If [deduplicate] is true, the returned list will deduplicate the input kanji list before returning the filtered results.
Future<List<String>> filterKanjiWithDbConnection(
  DatabaseExecutor connection,
  List<String> kanji,
  bool deduplicate,
) async {
  final Set<String> filteredKanji = await connection
      .rawQuery('''
      SELECT "literal"
      FROM "${KANJIDICTableNames.character}"
      WHERE "literal" IN (${kanji.map((_) => '?').join(',')})
    ''', kanji)
      .then((value) => value.map((e) => e['literal'] as String).toSet());

  if (deduplicate) {
    return filteredKanji.toList();
  } else {
    return kanji.where((k) => filteredKanji.contains(k)).toList();
  }
}

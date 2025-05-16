import 'package:jadb/search/word_search/word_search.dart';
import 'package:jadb/util/text_filtering.dart';
import 'package:sqflite_common/sqlite_api.dart';

SearchMode _determineSearchMode(String word) {
  final bool containsKanji = kanjiRegex.hasMatch(word);
  final bool containsAscii = RegExp(r'[A-Za-z]').hasMatch(word);

  if (containsKanji && containsAscii) {
    return SearchMode.MixedKanji;
  } else if (containsKanji) {
    return SearchMode.Kanji;
  } else if (containsAscii) {
    return SearchMode.English;
  } else if (word.contains(hiraganaRegex) || word.contains(katakanaRegex)) {
    return SearchMode.Kana;
  } else {
    return SearchMode.MixedKana;
  }
}

Future<List<int>> fetchEntryIds(
  DatabaseExecutor connection,
  String word,
  SearchMode searchMode,
  int pageSize,
  int? offset,
) async {
  if (searchMode == SearchMode.Auto) {
    searchMode = _determineSearchMode(word);
  }

  assert(
    word.isNotEmpty,
    'Word should not be empty when fetching entry IDs',
  );

  late final List<int> entryIds;
  if (searchMode == SearchMode.Kanji) {
    entryIds = (await connection.query(
      'JMdict_EntryByKanji',
      columns: ['entryId'],
      where: 'kanji LIKE ?',
      whereArgs: ['%$word%'],
      limit: pageSize,
      offset: offset,
    ))
        .map((row) => row['entryId'] as int)
        .toList();
  } else if (searchMode == SearchMode.Kana) {
    entryIds = (await connection.query(
      'JMdict_EntryByKana',
      columns: ['entryId'],
      where: 'kana LIKE ?',
      whereArgs: ['%$word%'],
      limit: pageSize,
      offset: offset,
    ))
        .map((row) => row['entryId'] as int)
        .toList();
  } else {
    entryIds = (await connection.query(
      'JMdict_EntryByEnglish',
      columns: ['entryId'],
      where: 'english LIKE ?',
      whereArgs: ['%$word%'],
      limit: pageSize,
      offset: offset,
    ))
        .map((row) => row['entryId'] as int)
        .toList();
  }

  return entryIds;
}

import 'package:sqflite_common/sqlite_api.dart';

Future<void> seedRADKFILEData(
  Iterable<String> blocks,
  Database db,
) async {
  final b = db.batch();

  for (final block in blocks) {
    final String radical = block[1];
    final List<String> kanjiList = block
        .replaceFirst(RegExp(r'.*\n'), '')
        .split('')
      ..removeWhere((e) => e == '' || e == '\n');

    for (final kanji in kanjiList.toSet()) {
      b.insert(
        'RADKFILE',
        {
          'radical': radical,
          'kanji': kanji,
        },
      );
    }
  }

  b.commit();
}

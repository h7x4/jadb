import 'package:sqflite_common/sqlite_api.dart';

import 'objects.dart';

Future<void> seedKANJIDICData(List<Character> characters, Database db) async {
  final b = db.batch();
  for (final c in characters) {
    // if (c.dictionaryReferences.any((e) =>
    //     c.dictionaryReferences
    //         .where((e2) => e.kanji == e2.kanji && e.type == e2.type)
    //         .length >
    //     1)) {
    //       print(c.dictionaryReferences.map((e) => e.sqlValue).toList());
    //     }
    b.insert(TableNames.character, c.sqlValue);
    for (final n in c.radicalName) {
      b.insert(TableNames.radicalName, {'kanji': c.literal, 'name': n});
    }
    for (final cp in c.codepoints) {
      b.insert(TableNames.codepoint, cp.sqlValue);
    }
    for (final r in c.radicals) {
      b.insert(TableNames.radical, r.sqlValue);
    }
    for (final sm in c.strokeMiscounts) {
      b.insert(
        TableNames.strokeMiscount,
        {
          'kanji': c.literal,
          'strokeCount': sm,
        },
      );
    }
    for (final v in c.variants) {
      b.insert(TableNames.variant, v.sqlValue);
    }
    for (final dr in c.dictionaryReferences) {
      // There are duplicate entries here
      b.insert(
        TableNames.dictionaryReference,
        dr.sqlValue,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final drm in c.dictionaryReferencesMoro) {
      b.insert(TableNames.dictionaryReferenceMoro, drm.sqlValue);
    }
    for (final q in c.querycodes) {
      b.insert(TableNames.queryCode, q.sqlValue);
    }
    for (final r in c.readings) {
      b.insert(TableNames.reading, r.sqlValue);
    }
    for (final k in c.kunyomi) {
      b.insert(TableNames.kunyomi, k.sqlValue);
    }
    for (final o in c.onyomi) {
      b.insert(TableNames.onyomi, o.sqlValue);
    }
    for (final m in c.meanings) {
      b.insert(TableNames.meaning, m.sqlValue);
    }
    for (final n in c.nanori) {
      b.insert(
        TableNames.nanori,
        {
          'kanji': c.literal,
          'nanori': n,
        },
      );
    }
  }
  b.commit();
}

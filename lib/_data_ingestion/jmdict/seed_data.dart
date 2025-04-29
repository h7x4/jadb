import 'dart:collection';

import 'package:collection/collection.dart';
import 'package:jadb/_data_ingestion/jmdict/objects.dart';
import 'package:jadb/util/romaji_transliteration.dart';
import 'package:sqflite_common/sqlite_api.dart';

class ResolvedXref {
  Entry entry;
  bool ambiguous;

  ResolvedXref(this.entry, this.ambiguous);
}

ResolvedXref resolveXref(
  SplayTreeMap<String, Set<Entry>> entriesByKanji,
  SplayTreeMap<String, Set<Entry>> entriesByReading,
  XRefParts xref,
) {
  List<Entry> candidateEntries = switch ((xref.kanjiRef, xref.readingRef)) {
    (null, null) =>
      throw Exception('Xref $xref has no kanji or reading reference'),
    (String k, null) => entriesByKanji[k]!.toList(),
    (null, String r) => entriesByReading[r]!.toList(),
    (String k, String r) =>
      entriesByKanji[k]!.intersection(entriesByReading[r]!).toList(),
  };

  // Filter out entries that don't have the number of senses specified in the xref
  if (xref.senseOrderNum != null) {
    candidateEntries
        .retainWhere((entry) => entry.senses.length >= xref.senseOrderNum!);
  }

  // If the xref has a reading ref but no kanji ref, and there are multiple
  // entries to choose from, prefer entries with empty kanji readings
  // if possible.
  if (xref.kanjiRef == null &&
      xref.readingRef != null &&
      candidateEntries.length > 1) {
    final candidatesWithEmptyKanji =
        candidateEntries.where((entry) => entry.kanji.length == 0).toList();

    if (candidatesWithEmptyKanji.isNotEmpty) {
      candidateEntries = candidatesWithEmptyKanji;
    }
  }

  // Having more senses is a cheap way to choose the most likely correct
  // entry in case there are multiple candidates left.
  candidateEntries.sortBy<num>((entry) => entry.senses.length);

  if (candidateEntries.length == 0) {
    throw Exception(
      'SKIPPING: Xref $xref has ${candidateEntries.length} entries, '
      'kanjiRef: ${xref.kanjiRef}, readingRef: ${xref.readingRef}, '
      'senseOrderNum: ${xref.senseOrderNum}',
    );
  } else if (candidateEntries.length > 1) {
    print(
      'WARNING: Xref $xref has ${candidateEntries.length} entries, '
      'kanjiRef: ${xref.kanjiRef}, readingRef: ${xref.readingRef}, '
      'senseOrderNum: ${xref.senseOrderNum}',
    );
    return ResolvedXref(candidateEntries.first, true);
  } else {
    return ResolvedXref(candidateEntries.first, false);
  }
}

Future<void> seedJMDictData(List<Entry> entries, Database db) async {
  print('  [JMdict] Batch 1 - Kanji and readings');
  Batch b = db.batch();
  for (final e in entries) {
    b.insert(TableNames.entry, e.sqlValue);
    for (final k in e.kanji) {
      b.insert(TableNames.kanjiElement, k.sqlValue..addAll({'entryId': e.id}));
      // b.insert(
      //   TableNames.entryByKana,
      //   {'entryId': e.id, 'kana': transliterateKatakanaToHiragana(k.reading)},
      //   // Some entries have the same reading twice with difference in katakana and hiragana
      //   conflictAlgorithm: ConflictAlgorithm.ignore,
      // );
      for (final i in k.info) {
        b.insert(
          TableNames.kanjiInfo,
          {
            'entryId': e.id,
            'reading': k.reading,
            'info': i,
          },
        );
      }
    }
    for (final r in e.readings) {
      b.insert(
        TableNames.readingElement,
        r.sqlValue..addAll({'entryId': e.id}),
      );

      b.insert(
        TableNames.entryByKana,
        {
          'entryId': e.id,
          'kana': transliterateKanaToLatin(r.reading),
        },
        // Some entries have the same reading twice with difference in katakana and hiragana
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      for (final i in r.info) {
        b.insert(
          TableNames.readingInfo,
          {
            'entryId': e.id,
            'reading': r.reading,
            'info': i,
          },
        );
      }
      for (final res in r.restrictions) {
        b.insert(
          TableNames.readingRestriction,
          {
            'entryId': e.id,
            'reading': r.reading,
            'restriction': res,
          },
        );
      }
    }

    for (final s in e.senses) {
      for (final g in s.glossary) {
        b.insert(
          TableNames.entryByEnglish,
          {
            'entryId': e.id,
            'english': g.phrase,
          },
          // Some entries have the same reading twice with difference in katakana and hiragana
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }
  }

  await b.commit();

  print('  [JMdict] Batch 2 - Senses');
  b = db.batch();
  for (final e in entries) {
    for (final s in e.senses) {
      b.insert(TableNames.sense, s.sqlValue..addAll({'entryId': e.id}));
      for (final d in s.dialects) {
        b.insert(TableNames.senseDialect, {'senseId': s.id, 'dialect': d});
      }
      for (final f in s.fields) {
        b.insert(TableNames.senseField, {'senseId': s.id, 'field': f});
      }
      for (final i in s.info) {
        b.insert(TableNames.senseInfo, {'senseId': s.id, 'info': i});
      }
      for (final m in s.misc) {
        b.insert(TableNames.senseMisc, {'senseId': s.id, 'misc': m});
      }
      for (final p in s.pos) {
        b.insert(TableNames.sensePOS, {'senseId': s.id, 'pos': p});
      }
      for (final l in s.languageSource) {
        b.insert(
          TableNames.senseLanguageSource,
          l.sqlValue..addAll({'senseId': s.id}),
        );
      }
      for (final rk in s.restrictedToKanji) {
        b.insert(
          TableNames.senseRestrictedToKanji,
          {'entryId': e.id, 'senseId': s.id, 'kanji': rk},
        );
      }
      for (final rr in s.restrictedToReading) {
        b.insert(
          TableNames.senseRestrictedToReading,
          {'entryId': e.id, 'senseId': s.id, 'reading': rr},
        );
      }
      for (final ls in s.languageSource) {
        b.insert(
          TableNames.senseLanguageSource,
          ls.sqlValue..addAll({'senseId': s.id}),
        );
      }
      for (final g in s.glossary) {
        b.insert(
          TableNames.senseGlossary,
          g.sqlValue..addAll({'senseId': s.id}),
        );
      }
    }
  }

  await b.commit();

  print('  [JMdict] Building xref trees');
  SplayTreeMap<String, Set<Entry>> entriesByKanji = SplayTreeMap();
  for (final entry in entries) {
    for (final kanji in entry.kanji) {
      if (entriesByKanji.containsKey(kanji.reading)) {
        entriesByKanji.update(kanji.reading, (list) => list..add(entry));
      } else {
        entriesByKanji.putIfAbsent(kanji.reading, () => {entry});
      }
    }
  }
  SplayTreeMap<String, Set<Entry>> entriesByReading = SplayTreeMap();
  for (final entry in entries) {
    for (final reading in entry.readings) {
      if (entriesByReading.containsKey(reading.reading)) {
        entriesByReading.update(reading.reading, (list) => list..add(entry));
      } else {
        entriesByReading.putIfAbsent(reading.reading, () => {entry});
      }
    }
  }

  print('  [JMdict] Batch 3 - Xrefs');
  b = db.batch();

  for (final e in entries) {
    for (final s in e.senses) {
      for (final xref in s.seeAlso) {
        final resolvedEntry = resolveXref(
          entriesByKanji,
          entriesByReading,
          xref,
        );

        b.insert(
          TableNames.senseSeeAlso,
          {
            'senseId': s.id,
            'xrefEntryId': resolvedEntry.entry.id,
            'seeAlsoKanji': xref.kanjiRef,
            'seeAlsoReading': xref.readingRef,
            'seeAlsoSense': xref.senseOrderNum,
            'ambiguous': resolvedEntry.ambiguous,
          },
        );
      }

      for (final ant in s.antonyms) {
        final resolvedEntry = resolveXref(
          entriesByKanji,
          entriesByReading,
          ant,
        );

        b.insert(TableNames.senseAntonyms, {
          'senseId': s.id,
          'xrefEntryId': resolvedEntry.entry.id,
          'antonymKanji': ant.kanjiRef,
          'antonymReading': ant.readingRef,
          'antonymSense': ant.senseOrderNum,
          'ambiguous': resolvedEntry.ambiguous,
        });
      }
    }
  }

  await b.commit();
}

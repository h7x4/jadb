import 'dart:collection';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:jadb/_data_ingestion/jmdict/objects.dart';
import 'package:jadb/table_names/jmdict.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// A wrapper for the result of resolving an xref, which includes the resolved entry and a flag
/// indicating whether the xref was ambiguous (i.e. could refer to multiple entries).
class ResolvedXref {
  final Entry entry;
  final bool ambiguous;

  const ResolvedXref(this.entry, this.ambiguous);
}

// A constant map of xref parts to jmdict id for unresolvable xrefs.
final xrefExceptions = {
  // NOTE: see https://www.edrdg.org/jmwsgi/entr.py?svc=jmdict&g=2870981.1~2369718 for details
  XRefParts(kanjiRef: 'プレストレスト', readingRef: 'コンクリート'): 2472380,
};

/// Resolves an xref (pair of kanji, optionally reading, and optionally sense number) to an a specific
/// JMdict entry, if possible.
///
/// If the xref is ambiguous (i.e. it could refer to multiple entries), the
/// first entry is returned, and the returned value is marked as ambiguous.
///
/// If the xref cannot be resolved to any entry at all, an exception is thrown.
ResolvedXref resolveXref(
  SplayTreeMap<String, Set<Entry>> entriesByKanji,
  SplayTreeMap<String, Set<Entry>> entriesByReading,
  XRefParts xref,
) {
  late List<Entry> candidateEntries;

  if (xrefExceptions.containsKey(xref)) {
    final exceptionEntryId = xrefExceptions[xref]!;
    // NOTE: this is slow, but we have few exceptions. Let's wait for JMdict XML-NG to be released so we can delete this :)
    final exceptionEntry =
        entriesByKanji.values
            .expand((set) => set)
            .firstWhereOrNull((entry) => entry.entryId == exceptionEntryId) ??
        entriesByReading.values
            .expand((set) => set)
            .firstWhereOrNull((entry) => entry.entryId == exceptionEntryId);

    if (exceptionEntry != null) {
      return ResolvedXref(exceptionEntry, false);
    } else {
      throw Exception(
        'Xref $xref matches an exception entry ID $exceptionEntryId, but that entry was not found among the candidates.',
      );
    }
  }

  switch ((xref.kanjiRef, xref.readingRef)) {
    case (null, null):
      throw Exception('Xref $xref has no kanji or reading reference');

    case (final String k, null):
      if (!entriesByKanji.containsKey(k)) {
        throw Exception(
          'Xref $xref has kanji reference "$k" but no entries found with that kanji',
        );
      }
      candidateEntries = entriesByKanji[k]!.toList();
      break;

    case (null, final String r):
      if (!entriesByReading.containsKey(r)) {
        throw Exception(
          'Xref $xref has reading reference "$r" but no entries found with that reading',
        );
      }
      candidateEntries = entriesByReading[r]!.toList();
      break;

    case (final String k, final String r):
      if (!entriesByKanji.containsKey(k)) {
        throw Exception(
          'Xref $xref has kanji reference "$k" but no entries found with that kanji',
        );
      }
      if (!entriesByReading.containsKey(r)) {
        throw Exception(
          'Xref $xref has reading reference "$r" but no entries found with that reading',
        );
      }
      candidateEntries = entriesByKanji[k]!
          .intersection(entriesByReading[r]!)
          .toList();
  }

  // Filter out entries that don't have the number of senses specified in the xref
  if (xref.senseOrderNum != null) {
    candidateEntries.retainWhere(
      (entry) => entry.senses.length >= xref.senseOrderNum!,
    );
  }

  // If the xref has a reading ref but no kanji ref, and there are multiple
  // entries to choose from, prefer entries with empty kanji readings
  // if possible.
  if (xref.kanjiRef == null &&
      xref.readingRef != null &&
      candidateEntries.length > 1) {
    final candidatesWithEmptyKanji = candidateEntries
        .where((entry) => entry.kanji.isEmpty)
        .toList();

    if (candidatesWithEmptyKanji.isNotEmpty) {
      candidateEntries = candidatesWithEmptyKanji;
    }
  }

  // Having more senses is a cheap way to choose the most likely correct
  // entry in case there are multiple candidates left.
  candidateEntries.sortBy<num>((entry) => entry.senses.length);

  if (candidateEntries.isEmpty) {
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

  if (Platform.environment['JMDICT_VERSION'] != null &&
      Platform.environment['JMDICT_DATE'] != null &&
      Platform.environment['JMDICT_HASH'] != null) {
    b.insert(JMdictTableNames.version, {
      'version': Platform.environment['JMDICT_VERSION']!,
      'date': Platform.environment['JMDICT_DATE']!,
      'hash': Platform.environment['JMDICT_HASH']!,
    });
  } else {
    print(
      'WARNING: JMDICT version information not found in environment variables. '
      'This may cause issues with future updates.',
    );
  }

  for (final e in entries) {
    b.insert(JMdictTableNames.entry, e.sqlValue);

    for (final k in e.kanji) {
      b.insert(JMdictTableNames.kanjiElement, k.sqlValue);

      for (final i in k.info) {
        b.insert(JMdictTableNames.kanjiInfo, {
          'elementId': k.elementId,
          'info': i,
        });
      }
    }

    for (final r in e.readings) {
      b.insert(JMdictTableNames.readingElement, r.sqlValue);

      for (final i in r.info) {
        b.insert(JMdictTableNames.readingInfo, {
          'elementId': r.elementId,
          'info': i,
        });
      }
      for (final res in r.restrictions) {
        b.insert(JMdictTableNames.readingRestriction, {
          'elementId': r.elementId,
          'restriction': res,
        });
      }
    }
  }

  await b.commit(noResult: true);

  print('  [JMdict] Batch 2 - Senses');
  b = db.batch();

  for (final e in entries) {
    for (final s in e.senses) {
      b.insert(JMdictTableNames.sense, s.sqlValue);
      for (final d in s.dialects) {
        b.insert(JMdictTableNames.senseDialect, {
          'senseId': s.senseId,
          'dialect': d,
        });
      }
      for (final f in s.fields) {
        b.insert(JMdictTableNames.senseField, {
          'senseId': s.senseId,
          'field': f,
        });
      }
      for (final i in s.info) {
        b.insert(JMdictTableNames.senseInfo, {'senseId': s.senseId, 'info': i});
      }
      for (final m in s.misc) {
        b.insert(JMdictTableNames.senseMisc, {'senseId': s.senseId, 'misc': m});
      }
      for (final p in s.pos) {
        b.insert(JMdictTableNames.sensePOS, {'senseId': s.senseId, 'pos': p});
      }
      for (final rk in s.restrictedToKanji) {
        b.insert(JMdictTableNames.senseRestrictedToKanji, {
          'senseId': s.senseId,
          'kanjiElementId': e.kanji
              .firstWhere((k) => k.reading == rk)
              .elementId,
        });
      }
      for (final rr in s.restrictedToReading) {
        b.insert(JMdictTableNames.senseRestrictedToReading, {
          'senseId': s.senseId,
          'readingElementId': e.readings
              .firstWhere((r) => r.reading == rr)
              .elementId,
        });
      }
      for (final ls in s.languageSource) {
        b.insert(
          JMdictTableNames.senseLanguageSource,
          ls.sqlValue..addAll({'senseId': s.senseId}),
        );
      }
      for (final g in s.glossary) {
        b.insert(
          JMdictTableNames.senseGlossary,
          g.sqlValue..addAll({'senseId': s.senseId}),
        );

        if (g.type != null) {
          b.insert(JMdictTableNames.senseGlossaryType, {
            'senseId': s.senseId,
            'phrase': g.phrase,
            'type': g.type!,
          });
        }
      }
    }
  }

  await b.commit(noResult: true);

  print('  [JMdict] Building xref trees');
  final SplayTreeMap<String, Set<Entry>> entriesByKanji = SplayTreeMap();
  final SplayTreeMap<String, Set<Entry>> entriesByReading = SplayTreeMap();

  for (final entry in entries) {
    for (final kanji in entry.kanji) {
      entriesByKanji.putIfAbsent(kanji.reading, () => {});
      entriesByKanji.update(kanji.reading, (set) => set..add(entry));
    }

    for (final reading in entry.readings) {
      entriesByReading.putIfAbsent(reading.reading, () => {});
      entriesByReading.update(reading.reading, (set) => set..add(entry));
    }
  }

  print('  [JMdict] Batch 3 - Xrefs');
  b = db.batch();

  for (final e in entries) {
    for (final s in e.senses) {
      final seenSeeAlsoXrefs = <int>{};
      for (final xref in s.seeAlso) {
        final resolvedEntry = resolveXref(
          entriesByKanji,
          entriesByReading,
          xref,
        );

        if (seenSeeAlsoXrefs.contains(resolvedEntry.entry.entryId)) {
          print(
            'WARNING: Skipping duplicate seeAlso xref from sense ${s.senseId} to entry ${resolvedEntry.entry.entryId}\n'
            '  (kanjiRef: ${xref.kanjiRef}, readingRef: ${xref.readingRef}, senseOrderNum: ${xref.senseOrderNum})',
          );
          continue;
        }
        seenSeeAlsoXrefs.add(resolvedEntry.entry.entryId);

        b.insert(JMdictTableNames.senseSeeAlso, {
          'senseId': s.senseId,
          'xrefEntryId': resolvedEntry.entry.entryId,
          'seeAlsoSense': xref.senseOrderNum != null
              ? xref.senseOrderNum! - 1
              : null,
          'ambiguous': resolvedEntry.ambiguous,
        });
      }

      final seenAntonymXrefs = <int>{};
      for (final ant in s.antonyms) {
        final resolvedEntry = resolveXref(
          entriesByKanji,
          entriesByReading,
          ant,
        );

        if (seenAntonymXrefs.contains(resolvedEntry.entry.entryId)) {
          print(
            'WARNING: Skipping duplicate antonym xref from sense ${s.senseId} to entry ${resolvedEntry.entry.entryId}\n'
            '  (kanjiRef: ${ant.kanjiRef}, readingRef: ${ant.readingRef}, senseOrderNum: ${ant.senseOrderNum})',
          );
          continue;
        }
        seenAntonymXrefs.add(resolvedEntry.entry.entryId);

        b.insert(JMdictTableNames.senseAntonyms, {
          'senseId': s.senseId,
          'xrefEntryId': resolvedEntry.entry.entryId,
          'antonymSense': ant.senseOrderNum != null
              ? ant.senseOrderNum! - 1
              : null,
          'ambiguous': resolvedEntry.ambiguous,
        });
      }
    }
  }

  await b.commit(noResult: true);
}

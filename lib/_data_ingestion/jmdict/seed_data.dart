import 'dart:io';

import 'package:jadb/_data_ingestion/jmdict/objects.dart';
import 'package:jadb/table_names/jmdict.dart';
import 'package:sqflite_common/sqlite_api.dart';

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

    for (final ls in e.languageSource) {
      b.insert(
        JMdictTableNames.entryLanguageSource,
        ls.sqlValue..addAll({'entryId': e.entryId}),
      );
    }

    for (final i in e.info) {
      b.insert(JMdictTableNames.entryInfo, {'entryId': e.entryId, 'info': i});
    }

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
      for (final (orderNum, g) in s.glossary.indexed) {
        b.insert(
          JMdictTableNames.senseGlossary,
          g.sqlValue..addAll({'senseId': s.senseId, 'orderNum': orderNum}),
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

  print('  [JMdict] Batch 3 - Xrefs');
  b = db.batch();

  for (final e in entries) {
    for (final s in e.senses) {
      for (final xref in s.seeAlso) {
        b.insert(JMdictTableNames.senseSeeAlso, {
          'senseId': s.senseId,
          'xrefEntryId': xref.entryId,
          'seeAlsoSense': xref.senseOrderNum != null
              ? xref.senseOrderNum! - 1
              : null,
        });
      }
      for (final xref in s.antonyms) {
        b.insert(JMdictTableNames.senseAntonyms, {
          'senseId': s.senseId,
          'xrefEntryId': xref.entryId,
          'antonymSense': xref.senseOrderNum != null
              ? xref.senseOrderNum! - 1
              : null,
        });
      }
      for (final xref in s.synonyms) {
        b.insert(JMdictTableNames.senseSynonyms, {
          'senseId': s.senseId,
          'xrefEntryId': xref.entryId,
          'synonymSense': xref.senseOrderNum != null
              ? xref.senseOrderNum! - 1
              : null,
        });
      }
    }
  }

  await b.commit(noResult: true);
}

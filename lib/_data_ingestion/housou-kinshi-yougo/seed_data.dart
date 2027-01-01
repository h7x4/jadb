import 'dart:io';

import 'package:jadb/_data_ingestion/housou-kinshi-yougo/objects.dart';
import 'package:jadb/table_names/housou_kinshi_yougo.dart';
import 'package:sqflite_common/sqlite_api.dart';

Future<void> seedHousouKinshiYougoData(
  List<ResolvedHousouKinshiYougoItem> items,
  Database db,
) async {
  final Batch b = db.batch();

  if (Platform.environment['HOUSOU_KINSHI_YOUGO_VERSION'] != null &&
      Platform.environment['HOUSOU_KINSHI_YOUGO_DATE'] != null &&
      Platform.environment['HOUSOU_KINSHI_YOUGO_HASH'] != null) {
    b.insert(HousouKinshiYougoTableNames.version, {
      'version': Platform.environment['HOUSOU_KINSHI_YOUGO_VERSION']!,
      'date': Platform.environment['HOUSOU_KINSHI_YOUGO_DATE']!,
      'hash': Platform.environment['HOUSOU_KINSHI_YOUGO_HASH']!,
    });
  } else {
    print(
      'WARNING: Housou kinshi yougo version information not found in environment variables. '
      'This may cause issues with future updates.',
    );
  }

  for (final (i, ResolvedHousouKinshiYougoItem(:item, :match))
      in items.indexed) {
    final wordId = i + 1;

    b.insert(HousouKinshiYougoTableNames.word, {
      'wordId': wordId,
      'entryId': match?.entryId,
      'word': item.word.word,
      'reading': item.word.reading,
      'wordClass': item.word.wordClass,
      'notes': item.notes,
    });

    if (match != null) {
      for (final sense in match.senses) {
        b.insert(HousouKinshiYougoTableNames.wordSense, {
          'wordId': wordId,
          'senseId': match.entryId * 100 + sense,
        });
      }
    }

    for (final (orderNum, replacement) in item.replacements.indexed) {
      b.insert(HousouKinshiYougoTableNames.replacement, {
        'wordId': wordId,
        'orderNum': orderNum,
        'entryId': items[i].replacementEntryIds[orderNum],
        'word': replacement.word,
        'reading': replacement.reading,
        'wordClass': replacement.wordClass,
      });
    }
  }

  await b.commit(noResult: true);
}

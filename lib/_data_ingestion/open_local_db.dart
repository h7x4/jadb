import 'dart:io';

import 'package:jadb/search.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens a local copy of the database.
///
/// [readWrite] is meant for building the database, trades crash safety for write speed.
Future<Database> openLocalDb({
  String? libsqlitePath,
  String? jadbPath,
  bool readWrite = false,
  bool verifyTablesExist = true,
}) async {
  jadbPath ??= Platform.environment['JADB_PATH'];
  jadbPath ??= Directory.current.uri.resolve('jadb.sqlite').path;

  jadbPath = File(jadbPath).resolveSymbolicLinksSync();

  if (!File(jadbPath).existsSync()) {
    throw Exception('JADB_PATH does not exist: $jadbPath');
  }

  final db = await createDatabaseFactoryFfi().openDatabase(
    jadbPath,
    options: OpenDatabaseOptions(
      onConfigure: (db) async {
        if (readWrite) {
          await db.execute('PRAGMA synchronous = OFF');
          await db.execute('PRAGMA journal_mode = OFF');
        }
        await db.execute('PRAGMA foreign_keys = ON');
      },
      readOnly: !readWrite,
    ),
  );

  if (verifyTablesExist) {
    await db.jadbVerifyTables();
  }

  return db;
}

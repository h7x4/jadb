import 'dart:ffi';
import 'dart:io';

import 'package:args/args.dart';
import 'package:jadb/_data_ingestion/jmdict/parser.dart';
import 'package:jadb/_data_ingestion/kanjidic/parser.dart';
import 'package:jadb/_data_ingestion/radkfile/parser.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqlite3/open.dart';

ArgParser argParser() {
  final parser = ArgParser();
  parser.addOption(
    'libsqlite',
    help:
        'Path to the SQLite library. This is used to load the SQLite library dynamically.',
    valueHelp: 'PATH',
    defaultsTo: Platform.environment['LIBSQLITE_PATH'],
  );
  return parser;
}

Future<void> main(List<String> arguments) async {
  final parser = argParser();
  final ArgResults args = parser.parse(arguments);

  if (args.option('libsqlite') == null) {
    print(parser.usage);
    exit(64);
  }

  final db = await createDatabaseFactoryFfi(ffiInit: () {
    open.overrideForAll(() => DynamicLibrary.open(args.option('libsqlite')!));
  }).openDatabase(Directory.current.uri.resolve('jadb.sqlite').path);

  await addDataFromJMdict(db);
  await addDataFromRADKFILE(db);
  await addDataFromKANJIDIC(db);
}

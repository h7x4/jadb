import 'dart:ffi';
import 'dart:io';

import 'package:args/args.dart';
import 'package:jadb/search.dart';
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

  parser.addOption(
    'jadb',
    help: 'Path to the SQLite database file.',
    valueHelp: 'PATH',
    mandatory: true,
  );

  return parser;
}

Future<void> main(List<String> arguments) async {
  final parser = argParser();
  final ArgResults args = parser.parse(arguments);

  if (args.option('libsqlite') == null || !args.wasParsed('jadb')) {
    print(parser.usage);
    exit(64);
  }

  final db = await createDatabaseFactoryFfi(ffiInit: () {
    open.overrideForAll(() => DynamicLibrary.open(args.option('libsqlite')!));
  }).openDatabase(Directory.current.uri.resolve(args.option('jadb')!).path);

  final result = await JaDBConnection(db).searchKanji('漢');

  if (result == null) {
    print("No such kanji");
  } else {
    print(result.toJson().toString());
  }
}

import 'package:jadb/models/create_empty_db.dart';
import 'package:jadb/search.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// import 'package:sqlite3/open.dart';
import 'package:test/test.dart';

Future<DatabaseExecutor> setupInMemoryDatabase() async {
  final dbConnection = await createDatabaseFactoryFfi().openDatabase(
    ':memory:',
  );

  return dbConnection;
}

void main() {
  test('Create empty db', () async {
    final db = await setupInMemoryDatabase();

    await createEmptyDb(db);

    await db.jadbVerifyTables();
  });
}

import 'package:jadb/search.dart';
import 'package:test/test.dart';

import 'setup_database_connection.dart';

void main() {
  test('Filter kanji', () async {
    final connection = await setupDatabaseConnection();

    final result = await connection.filterKanji([
      'a',
      'b',
      'c',
      '漢',
      '字',
      '地',
      '字',
      'か',
      'な',
      '.',
      '!',
      '@',
      ';',
      '々',
    ], deduplicate: false);

    expect(result.join(), '漢字地字');
  });

  test('Filter kanji - deduplicate', () async {
    final connection = await setupDatabaseConnection();

    final result = await connection.filterKanji([
      'a',
      'b',
      'c',
      '漢',
      '字',
      '地',
      '字',
      'か',
      'な',
      '.',
      '!',
      '@',
      ';',
      '々',
    ], deduplicate: true);

    expect(result.join(), '漢字地');
  });
}

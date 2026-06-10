import 'package:benchmark_harness/benchmark_harness.dart';
import 'package:jadb/search.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../test/search/setup_database_connection.dart';

class EnglishWordSearchBenchmark extends AsyncBenchmarkBase {
  Database? connection;

  static final List<String> searchTerms = [
    'kana',
    'kanji',
    'cute',
    'sushi',
    'ramen',
  ];

  EnglishWordSearchBenchmark() : super('EnglishWordSearchBenchmark');

  static Future<void> main() async {
    print('Running EnglishWordSearchBenchmark...');
    await EnglishWordSearchBenchmark().report();
    print('Finished EnglishWordSearchBenchmark');
  }

  @override
  Future<void> setup() async {
    connection = await setup_database_connection();
  }

  @override
  Future<void> run() async {
    for (final term in searchTerms) {
      final result = await connection!.jadbSearchWord(term);
      assert(
        result?.isNotEmpty ?? false,
        'Expected search results for term "$term"',
      );
    }
  }

  @override
  Future<void> teardown() async {
    await connection?.close();
  }

  // @override
  // Future<void> exercise() => run();
}

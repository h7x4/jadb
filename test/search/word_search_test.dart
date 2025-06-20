import 'package:jadb/search.dart';
import 'package:test/test.dart';

import 'setup_database_connection.dart';

void main() {
  test("Search a word", () async {
    final connection = await setup_database_connection();
    final result = await connection.jadbSearchWord("kana");
    expect(result, isNotNull);
  });

  test("Get a word by id", () async {
    final connection = await setup_database_connection();
    final result = await connection.jadbGetWordById(1577090);
    expect(result, isNotNull);
  });

  test(
    "Serialize all words",
    () async {
      final connection = await setup_database_connection();

      // Test serializing all words
      for (final letter in "aiueoksthnmyrw".split("")) {
        await connection.jadbSearchWord(letter);
      }
    },
    timeout: Timeout.factor(100),
    skip: "Very slow test",
  );
}

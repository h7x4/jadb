import 'package:test/test.dart';

import 'setup_database_connection.dart';

void main() {
  test("Search a word", () async {
    final connection = await setup_database_connection();

    final result = await connection.searchWord("kana");
    expect(result, isNotNull);
  });

  test(
    "Serialize all words",
    () async {
      final connection = await setup_database_connection();

      // Test serializing all words
      for (final letter in "aiueoksthnmyrw".split("")) {
        await connection.searchWord(letter);
      }
    },
    timeout: Timeout.factor(100),
    skip: "Very slow test",
  );
}

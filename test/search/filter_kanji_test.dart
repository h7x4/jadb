import 'package:jadb/search.dart';
import 'package:test/test.dart';

import 'setup_database_connection.dart';

void main() {
  test("Filter kanji", () async {
    final connection = await setup_database_connection();

    final result = await connection.filterKanji(
      [
        "a",
        "b",
        "c",
        "漢",
        "字",
        "地",
        "字",
        "か",
        "な",
        ".",
        "!",
        "@",
        ";",
        "々",
      ],
      deduplicate: false,
    );

    expect(result.join(), "漢字地字");
  });
}

import 'package:collection/collection.dart';
import 'package:jadb/util/jouyou_kanji.dart';
import 'package:test/test.dart';

void main() {
  test("Assert 2136 kanji in jouyou set", () {
    expect(JOUYOU_KANJI.values.flattenedToSet.length, 2136);
  });
}

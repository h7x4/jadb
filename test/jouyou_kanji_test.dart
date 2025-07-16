import 'package:collection/collection.dart';
import 'package:jadb/const_data/kanji_grades.dart';
import 'package:test/test.dart';

void main() {
  test('Assert 2136 kanji in jouyou set', () {
    expect(JOUYOU_KANJI_BY_GRADES.values.flattenedToSet.length, 2136);
  });
}

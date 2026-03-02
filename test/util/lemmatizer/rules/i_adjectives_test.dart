import 'package:jadb/util/lemmatizer/rules/i_adjectives.dart';
import 'package:test/test.dart';

void main() {
  test('Test i-adjective Base Rule', () {
    expect(iAdjectiveBase.matches('怪しい'), true);
    expect(iAdjectiveBase.apply('怪しい'), ['怪しい']);
  });


  test('Test i-adjective Negative Rule', () {
    expect(iAdjectiveNegative.matches('怪しくない'), true);
    expect(iAdjectiveNegative.apply('怪しくない'), ['怪しい']);
  });
}

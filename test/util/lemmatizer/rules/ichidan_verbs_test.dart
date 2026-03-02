import 'package:jadb/util/lemmatizer/rules/ichidan_verbs.dart';
import 'package:test/test.dart';

void main() {
  test('Test Ichidan Verb Base Rule', () {
    expect(ichidanVerbBase.matches('食べる'), true);
    expect(ichidanVerbBase.apply('食べる'), ['食べる']);
  });

  test('Test Ichidan Verb Negative Rule', () {
    expect(ichidanVerbNegative.matches('食べない'), true);
    expect(ichidanVerbNegative.apply('食べない'), ['食べる']);
  });
}

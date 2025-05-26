
import 'package:jadb/util/lemmatizer/lemmatizer.dart';

List<LemmatizationRule> iAdjectiveLemmatizationRules = [
  LemmatizationRule.simple(
    name: 'I adjective - base form',
    terminal: true,
    pattern: 'い',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
  LemmatizationRule.simple(
    name: 'I adjective - negative form',
    pattern: 'くない',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
  LemmatizationRule.simple(
    name: 'I adjective - past form',
    pattern: 'かった',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
  LemmatizationRule.simple(
    name: 'I adjective - negative past form',
    pattern: 'くなかった',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
  LemmatizationRule.simple(
    name: 'I adjective - te-form',
    pattern: 'くて',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
  LemmatizationRule.simple(
    name: 'I adjective - conditional form',
    pattern: 'ければ',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
  LemmatizationRule.simple(
    name: 'I adjective - volitional form',
    pattern: 'かろう',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
  LemmatizationRule.simple(
    name: 'I adjective - continuative form',
    pattern: 'く',
    replacement: 'い',
    validChildClasses: [WordClass.iAdjective],
    wordClass: WordClass.iAdjective,
  ),
];

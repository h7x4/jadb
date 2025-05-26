import 'package:jadb/util/lemmatizer/lemmatizer.dart';
import 'package:jadb/util/lemmatizer/rules/godan-verbs.dart';
import 'package:jadb/util/lemmatizer/rules/i-adjectives.dart';
import 'package:jadb/util/lemmatizer/rules/ichidan-verbs.dart';

List<LemmatizationRule> lemmatizationRules = [
  ...ichidanVerbLemmatizationRules,
  ...godanVerbLemmatizationRules,
  ...iAdjectiveLemmatizationRules,
];

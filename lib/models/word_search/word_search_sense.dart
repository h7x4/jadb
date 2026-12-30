import 'package:jadb/models/jmdict/jmdict_dialect.dart';
import 'package:jadb/models/jmdict/jmdict_field.dart';
import 'package:jadb/models/jmdict/jmdict_misc.dart';
import 'package:jadb/models/jmdict/jmdict_pos.dart';
import 'package:jadb/models/word_search/word_search_sense_language_source.dart';
import 'package:jadb/models/word_search/word_search_xref_entry.dart';

class WordSearchSense {
  /// The meaning(s) of the word.
  final List<String> englishDefinitions;

  /// Type of word (Noun, Verb, etc.).
  final List<JMdictPOS> partsOfSpeech;

  /// Relevant words.
  final List<WordSearchXrefEntry> seeAlso;

  /// Words with opposite meaning.
  final List<WordSearchXrefEntry> antonyms;

  /// Words with the same meaning.
  final List<WordSearchXrefEntry> synonyms;

  /// Restrictions on which of the readings of the parent entry this sense applies to.
  final List<String> restrictedToReading;

  /// Restrictions on which of the kanji of the parent entry this sense applies to.
  final List<String> restrictedToKanji;

  /// Tags for which domains or fields of expertise that this sense is relevant to.
  final List<JMdictField> fields;

  /// Tags for which dialects this sense is used in.
  final List<JMdictDialect> dialects;

  /// Tags for miscellaneous information.
  final List<JMdictMisc> misc;

  /// Extra information about the sense.
  final List<String> info;

  // TODO: there is a lot more info to collect in the languageSource data

  /// Information about the the origin of the word, if loaned from another language.
  final List<WordSearchSenseLanguageSource> languageSource;

  // TODO: add example sentences

  const WordSearchSense({
    required this.englishDefinitions,
    required this.partsOfSpeech,
    required this.seeAlso,
    required this.antonyms,
    required this.synonyms,
    required this.restrictedToReading,
    required this.restrictedToKanji,
    required this.fields,
    required this.dialects,
    required this.misc,
    required this.info,
    required this.languageSource,
  });

  bool get isEmpty =>
      englishDefinitions.isEmpty &&
      partsOfSpeech.isEmpty &&
      seeAlso.isEmpty &&
      antonyms.isEmpty &&
      synonyms.isEmpty &&
      restrictedToReading.isEmpty &&
      restrictedToKanji.isEmpty &&
      fields.isEmpty &&
      dialects.isEmpty &&
      misc.isEmpty &&
      info.isEmpty &&
      languageSource.isEmpty;

  Map<String, dynamic> toJson() => {
    'englishDefinitions': englishDefinitions,
    'partsOfSpeech': partsOfSpeech.map((e) => e.toJson()).toList(),
    'seeAlso': seeAlso.map((e) => e.toJson()).toList(),
    'antonyms': antonyms.map((e) => e.toJson()).toList(),
    'synonyms': synonyms.map((e) => e.toJson()).toList(),
    'restrictedToReading': restrictedToReading,
    'restrictedToKanji': restrictedToKanji,
    'fields': fields.map((e) => e.toJson()).toList(),
    'dialects': dialects.map((e) => e.toJson()).toList(),
    'misc': misc.map((e) => e.toJson()).toList(),
    'info': info,
    'languageSource': languageSource.map((e) => e.toJson()).toList(),
  };

  factory WordSearchSense.fromJson(Map<String, dynamic> json) =>
      WordSearchSense(
        englishDefinitions: List<String>.from(json['englishDefinitions']),
        partsOfSpeech: (json['partsOfSpeech'] as List)
            .map((e) => JMdictPOS.fromJson(e))
            .toList(),
        seeAlso: (json['seeAlso'] as List)
            .map((e) => WordSearchXrefEntry.fromJson(e))
            .toList(),
        antonyms: (json['antonyms'] as List)
            .map((e) => WordSearchXrefEntry.fromJson(e))
            .toList(),
        synonyms: (json['synonyms'] as List)
            .map((e) => WordSearchXrefEntry.fromJson(e))
            .toList(),
        restrictedToReading: List<String>.from(json['restrictedToReading']),
        restrictedToKanji: List<String>.from(json['restrictedToKanji']),
        fields: (json['fields'] as List)
            .map((e) => JMdictField.fromJson(e))
            .toList(),
        dialects: (json['dialects'] as List)
            .map((e) => JMdictDialect.fromJson(e))
            .toList(),
        misc: (json['misc'] as List)
            .map((e) => JMdictMisc.fromJson(e))
            .toList(),
        info: List<String>.from(json['info']),
        languageSource: (json['languageSource'] as List)
            .map((e) => WordSearchSenseLanguageSource.fromJson(e))
            .toList(),
      );
}

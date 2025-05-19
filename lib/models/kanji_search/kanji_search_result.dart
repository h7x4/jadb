import 'package:equatable/equatable.dart';

import 'kanji_search_radical.dart';

class KanjiSearchResult extends Equatable {
  /// The kanji symbol
  final String kanji;

  /// The school level that the kanji is taught in, if applicable.
  final String? taughtIn;

  /// The lowest JLPT exam that this kanji is likely to appear in, if applicable.
  ///
  /// 'N5' or 'N4' or 'N3' or 'N2' or 'N1'.
  final String? jlptLevel;

  /// A number representing this kanji's frequency rank in newspapers, if applicable.
  final int? newspaperFrequencyRank;

  /// How many strokes this kanji is typically drawn in.
  final int strokeCount;

  /// The meanings of the kanji.
  final List<String> meanings;

  /// This character's kunyomi.
  final List<String> kunyomi;

  /// This character's onyomi.
  final List<String> onyomi;

  // /// Examples of this character's kunyomi being used.
  // final List<YomiExample> kunyomiExamples;

  // /// Examples of this character's onyomi being used.
  // final List<YomiExample> onyomiExamples;

  /// Information about this character's radical, if applicable.
  final KanjiSearchRadical? radical;

  /// All radicals/kanji parts that make up this kanji.
  ///
  /// Note that this list might not always be complete.
  final List<String> parts;

  /// Ids for the kanji's symbol in different encoding systems
  /// (e.g. JIS213, JIS208, UCS, etc.)
  final Map<String, String> codepoints;

  /// The kanji's nanori readings.
  ///
  /// Nanori readings are special readings of kanji used in names.
  final List<String> nanori;

  /// How to read this kanji in different languages.
  final Map<String, List<String>> alternativeLanguageReadings;

  /// Common miscounts of the kanji's strokes.
  final List<int> strokeMiscounts;

  /// Query codes for looking up this kanji in different indexing systems.
  final Map<String, List<String>> queryCodes;

  /// References to other dictionaries that contain this kanji.
  final Map<String, String> dictionaryReferences;

  const KanjiSearchResult({
    required this.kanji,
    required this.taughtIn,
    required this.jlptLevel,
    required this.newspaperFrequencyRank,
    required this.strokeCount,
    required this.meanings,
    required this.kunyomi,
    required this.onyomi,
    // this.kunyomiExamples = const [],
    // this.onyomiExamples = const [],
    required this.radical,
    required this.parts,
    required this.codepoints,
    required this.nanori,
    required this.alternativeLanguageReadings,
    required this.strokeMiscounts,
    required this.queryCodes,
    required this.dictionaryReferences,
  });

  @override
  // ignore: public_member_api_docs
  List<Object?> get props => [
        taughtIn,
        jlptLevel,
        newspaperFrequencyRank,
        strokeCount,
        meanings,
        kunyomi,
        onyomi,
        // kunyomiExamples,
        // onyomiExamples,
        radical,
        parts,
        codepoints,
        kanji,
        nanori,
        alternativeLanguageReadings,
        strokeMiscounts,
        queryCodes,
        dictionaryReferences,
      ];

  Map<String, dynamic> toJson() => {
        'kanji': kanji,
        'taughtIn': taughtIn,
        'jlptLevel': jlptLevel,
        'newspaperFrequencyRank': newspaperFrequencyRank,
        'strokeCount': strokeCount,
        'meanings': meanings,
        'kunyomi': kunyomi,
        'onyomi': onyomi,
        // 'onyomiExamples': onyomiExamples,
        // 'kunyomiExamples': kunyomiExamples,
        'radical': radical?.toJson(),
        'parts': parts,
        // 'strokeOrderDiagramUri': strokeOrderDiagramUri,
        // 'strokeOrderSvgUri': strokeOrderSvgUri,
        // 'strokeOrderGifUri': strokeOrderGifUri,
        // 'uri': uri,
        'codepoints': codepoints,
        'nanori': nanori,
        'alternativeLanguageReadings': alternativeLanguageReadings,
        'strokeMiscounts': strokeMiscounts,
        'queryCodes': queryCodes,
        'dictionaryReferences': dictionaryReferences,
      };

  factory KanjiSearchResult.fromJson(Map<String, dynamic> json) {
    return KanjiSearchResult(
      kanji: json['kanji'] as String,
      taughtIn: json['taughtIn'] as String?,
      jlptLevel: json['jlptLevel'] as String?,
      newspaperFrequencyRank: json['newspaperFrequencyRank'] as int?,
      strokeCount: json['strokeCount'] as int,
      meanings: (json['meanings'] as List).map((e) => e as String).toList(),
      kunyomi: (json['kunyomi'] as List).map((e) => e as String).toList(),
      onyomi: (json['onyomi'] as List).map((e) => e as String).toList(),
      // kunyomiExamples: (json['kunyomiExamples'] as List)
      //     .map((e) => YomiExample.fromJson(e))
      //     .toList(),
      // onyomiExamples: (json['onyomiExamples'] as List)
      //     .map((e) => YomiExample.fromJson(e))
      //     .toList(),
      radical: json['radical'] != null
          ? KanjiSearchRadical.fromJson(json['radical'])
          : null,
      parts: (json['parts'] as List).map((e) => e as String).toList(),
      codepoints: (json['codepoints'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value as String),
      ),
      nanori: (json['nanori'] as List).map((e) => e as String).toList(),
      alternativeLanguageReadings:
          (json['alternativeLanguageReadings'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          key,
          (value as List).map((e) => e as String).toList(),
        ),
      ),
      strokeMiscounts:
          (json['strokeMiscounts'] as List).map((e) => e as int).toList(),
      queryCodes: (json['queryCodes'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          key,
          (value as List).map((e) => e as String).toList(),
        ),
      ),
      dictionaryReferences:
          (json['dictionaryReferences'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value as String),
      ),
    );
  }
}

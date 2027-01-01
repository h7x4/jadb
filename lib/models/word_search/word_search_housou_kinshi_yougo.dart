/// A word avoided in Japanese broadcasting.
class WordSearchHousouKinshiYougo {
  /// Might be spelled differently from the dictionary entry.
  final String word;

  final String reading;

  final String? notes;

  /// The affected senses, empty if unknown.
  final List<int> senseIndices;

  final List<WordSearchHousouKinshiYougoReplacement> replacements;

  const WordSearchHousouKinshiYougo({
    required this.word,
    required this.reading,
    this.notes,
    this.senseIndices = const [],
    this.replacements = const [],
  });

  Map<String, Object?> toJson() => {
    'word': word,
    'reading': reading,
    'notes': notes,
    'senseIndices': senseIndices,
    'replacements': replacements.map((e) => e.toJson()).toList(),
  };

  factory WordSearchHousouKinshiYougo.fromJson(Map<String, dynamic> json) =>
      WordSearchHousouKinshiYougo(
        word: json['word'] as String,
        reading: json['reading'] as String,
        notes: json['notes'] as String?,
        senseIndices: List<int>.from(json['senseIndices']),
        replacements: (json['replacements'] as List<dynamic>)
            .map((e) => WordSearchHousouKinshiYougoReplacement.fromJson(e))
            .toList(),
      );
}

class WordSearchHousouKinshiYougoReplacement {
  final String word;
  final String reading;

  final int? entryId;

  const WordSearchHousouKinshiYougoReplacement({
    required this.word,
    required this.reading,
    this.entryId,
  });

  Map<String, Object?> toJson() => {
    'word': word,
    'reading': reading,
    'entryId': entryId,
  };

  factory WordSearchHousouKinshiYougoReplacement.fromJson(
    Map<String, dynamic> json,
  ) => WordSearchHousouKinshiYougoReplacement(
    word: json['word'] as String,
    reading: json['reading'] as String,
    entryId: json['entryId'] as int?,
  );
}

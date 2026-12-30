/// A reference to a foreign language where this word originates from.
class WordSearchLanguageSource {
  final String language;
  final String? phrase;
  final bool fullyDescribesSense;
  final bool constructedFromSmallerWords;

  const WordSearchLanguageSource({
    required this.language,
    this.phrase,
    this.fullyDescribesSense = true,
    this.constructedFromSmallerWords = false,
  });

  Map<String, Object?> toJson() => {
    'language': language,
    'phrase': phrase,
    'fullyDescribesSense': fullyDescribesSense,
    'constructedFromSmallerWords': constructedFromSmallerWords,
  };

  factory WordSearchLanguageSource.fromJson(Map<String, dynamic> json) =>
      WordSearchLanguageSource(
        language: json['language'],
        phrase: json['phrase'],
        fullyDescribesSense: json['fullyDescribesSense'] ?? true,
        constructedFromSmallerWords:
            json['constructedFromSmallerWords'] ?? false,
      );
}

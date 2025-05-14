/// A reference to a foreign language where this sense originates from.
class WordSearchSenseLanguageSource {
  final String language;
  final String? phrase;
  final bool fullyDescribesSense;
  final bool constructedFromSmallerWords;

  const WordSearchSenseLanguageSource({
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

  factory WordSearchSenseLanguageSource.fromJson(Map<String, dynamic> json) =>
      WordSearchSenseLanguageSource(
        language: json['language'],
        phrase: json['phrase'],
        fullyDescribesSense: json['fullyDescribesSense'] ?? true,
        constructedFromSmallerWords:
            json['constructedFromSmallerWords'] ?? false,
      );
}

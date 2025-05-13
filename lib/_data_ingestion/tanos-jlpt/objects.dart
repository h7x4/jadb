class JLPTRankedWord {
  final List<String> readings;
  final String? kanji;
  final String jlptLevel;
  final List<String> meanings;

  const JLPTRankedWord({
    required this.readings,
    this.kanji,
    required this.jlptLevel,
    required this.meanings,
  });

  @override
  String toString() =>
      '(${jlptLevel},${kanji},"${readings.join(",")}","${meanings.join(",")})';
}

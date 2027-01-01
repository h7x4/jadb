class JLPTRankedWord {
  final List<String> readings;
  final List<String> kanji;
  final String jlptLevel;
  final List<String> meanings;

  const JLPTRankedWord({
    required this.readings,
    this.kanji = const [],
    required this.jlptLevel,
    required this.meanings,
  });

  @override
  String toString() =>
      '($jlptLevel,"${kanji.join(",")}","${readings.join(",")}","${meanings.join(",")})';
}

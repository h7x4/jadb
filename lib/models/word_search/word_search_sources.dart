/// A class representing which sources were used to make up the data for
/// a word search result.
class WordSearchSources {
  /// Whether JMdict was used.
  final bool jmdict;

  /// Whether JMnedict was used.
  final bool jmnedict;

  const WordSearchSources({this.jmdict = true, this.jmnedict = false});

  factory WordSearchSources.empty() => const WordSearchSources();

  Map<String, Object?> get sqlValue => {'jmdict': jmdict, 'jmnedict': jmnedict};

  Map<String, dynamic> toJson() => {'jmdict': jmdict, 'jmnedict': jmnedict};

  factory WordSearchSources.fromJson(Map<String, dynamic> json) =>
      WordSearchSources(
        jmdict: json['jmdict'] as bool? ?? true,
        jmnedict: json['jmnedict'] as bool? ?? false,
      );
}

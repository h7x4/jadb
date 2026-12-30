import 'package:jadb/_data_ingestion/sql_writable.dart';

abstract class Element extends SQLWritable {
  final int elementId;
  final String reading;
  final int? news;
  final int? ichi;
  final int? spec;
  final int? gai;
  final int? nf;
  Element({
    required this.elementId,
    required this.reading,
    this.news,
    this.ichi,
    this.spec,
    this.gai,
    this.nf,
  });

  @override
  Map<String, Object?> get sqlValue => {
    'elementId': elementId,
    'reading': reading,
    'news': news,
    'ichi': ichi,
    'spec': spec,
    'gai': gai,
    'nf': nf,
  };
}

class KanjiElement extends Element {
  List<String> info;

  KanjiElement({
    this.info = const [],
    required super.elementId,
    required super.reading,
    super.news,
    super.ichi,
    super.spec,
    super.gai,
    super.nf,
  });

  @override
  Map<String, Object?> get sqlValue => {...super.sqlValue};
}

class ReadingElement extends Element {
  bool readingDoesNotMatchKanji;
  List<String> info;
  List<String> restrictions;

  ReadingElement({
    required this.readingDoesNotMatchKanji,
    this.info = const [],
    this.restrictions = const [],
    required super.elementId,
    required super.reading,
    super.news,
    super.ichi,
    super.spec,
    super.gai,
    super.nf,
  });

  @override
  Map<String, Object?> get sqlValue => {
    ...super.sqlValue,
    'readingDoesNotMatchKanji': readingDoesNotMatchKanji,
  };
}

class LanguageSource extends SQLWritable {
  final String language;
  final String? phrase;
  final bool fullyDescribesSense;
  final bool constructedFromSmallerWords;

  const LanguageSource({
    required this.language,
    required this.phrase,
    this.fullyDescribesSense = true,
    this.constructedFromSmallerWords = false,
  });

  @override
  Map<String, Object?> get sqlValue => {
    'language': language,
    'phrase': phrase,
    'fullyDescribesSense': fullyDescribesSense,
    'constructedFromSmallerWords': constructedFromSmallerWords,
  };
}

class Glossary extends SQLWritable {
  final String language;
  final String phrase;
  final String? type;

  const Glossary({required this.language, required this.phrase, this.type});

  @override
  Map<String, Object?> get sqlValue => {
    // 'language': language,
    'phrase': phrase,
  };
}

class XRef {
  final int entryId;

  /// 1-indexed
  final int? senseOrderNum;

  const XRef({required this.entryId, this.senseOrderNum});
}

class Sense extends SQLWritable {
  final int senseId;
  final List<XRef> antonyms;
  final List<String> dialects;
  final List<String> fields;
  final List<String> info;
  final List<LanguageSource> languageSource;
  final List<Glossary> glossary;
  final List<String> misc;
  final List<String> pos;
  final List<String> restrictedToKanji;
  final List<String> restrictedToReading;
  final List<XRef> seeAlso;
  final List<XRef> synonyms;

  const Sense({
    required this.senseId,
    this.antonyms = const [],
    this.dialects = const [],
    this.fields = const [],
    this.info = const [],
    this.languageSource = const [],
    this.glossary = const [],
    this.misc = const [],
    this.pos = const [],
    this.restrictedToKanji = const [],
    this.restrictedToReading = const [],
    this.seeAlso = const [],
    this.synonyms = const [],
  });

  @override
  Map<String, Object?> get sqlValue => {'senseId': senseId};

  bool get isEmpty =>
      antonyms.isEmpty &&
      dialects.isEmpty &&
      fields.isEmpty &&
      info.isEmpty &&
      languageSource.isEmpty &&
      glossary.isEmpty &&
      misc.isEmpty &&
      pos.isEmpty &&
      restrictedToKanji.isEmpty &&
      restrictedToReading.isEmpty &&
      seeAlso.isEmpty &&
      synonyms.isEmpty;
}

class Entry extends SQLWritable {
  final int entryId;
  final List<KanjiElement> kanji;
  final List<ReadingElement> readings;
  final List<String> info;
  final List<Sense> senses;

  const Entry({
    required this.entryId,
    required this.kanji,
    required this.readings,
    this.info = const [],
    required this.senses,
  });

  @override
  Map<String, Object?> get sqlValue => {'entryId': entryId};
}

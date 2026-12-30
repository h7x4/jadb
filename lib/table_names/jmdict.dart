abstract class JMdictTableNames {
  static const String version = 'JMdict_Version';
  static const String entry = 'JMdict_Entry';
  static const String entryInfo = 'JMdict_EntryInfo';
  static const String kanjiElement = 'JMdict_KanjiElement';
  static const String kanjiInfo = 'JMdict_KanjiElementInfo';
  static const String readingElement = 'JMdict_ReadingElement';
  static const String readingInfo = 'JMdict_ReadingElementInfo';
  static const String readingRestriction = 'JMdict_ReadingElementRestriction';
  static const String sense = 'JMdict_Sense';
  static const String senseAntonyms = 'JMdict_SenseAntonym';
  static const String senseDialect = 'JMdict_SenseDialect';
  static const String senseField = 'JMdict_SenseField';
  static const String senseGlossary = 'JMdict_SenseGlossary';
  static const String senseGlossaryType = 'JMdict_SenseGlossaryType';
  static const String senseInfo = 'JMdict_SenseInfo';
  static const String senseMisc = 'JMdict_SenseMisc';
  static const String sensePOS = 'JMdict_SensePOS';
  static const String senseLanguageSource = 'JMdict_SenseLanguageSource';
  static const String senseRestrictedToKanji = 'JMdict_SenseRestrictedToKanji';
  static const String senseRestrictedToReading =
      'JMdict_SenseRestrictedToReading';
  static const String senseSeeAlso = 'JMdict_SenseSeeAlso';
  static const String senseSynonyms = 'JMdict_SenseSynonym';

  static Set<String> get allTables => {
    version,
    entry,
    entryInfo,
    kanjiElement,
    kanjiInfo,
    readingElement,
    readingInfo,
    readingRestriction,
    sense,
    senseAntonyms,
    senseDialect,
    senseField,
    senseGlossary,
    senseGlossaryType,
    senseInfo,
    senseMisc,
    sensePOS,
    senseLanguageSource,
    senseRestrictedToKanji,
    senseRestrictedToReading,
    senseSeeAlso,
    senseSynonyms,
  };
}

abstract class JMdictTableNames {
  static const String entry = 'JMdict_Entry';
  static const String entryByKana = 'JMdict_EntryByKana';
  static const String entryByEnglish = 'JMdict_EntryByEnglish';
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
  static const String senseInfo = 'JMdict_SenseInfo';
  static const String senseMisc = 'JMdict_SenseMisc';
  static const String sensePOS = 'JMdict_SensePOS';
  static const String senseLanguageSource = 'JMdict_SenseLanguageSource';
  static const String senseRestrictedToKanji = 'JMdict_SenseRestrictedToKanji';
  static const String senseRestrictedToReading =
      'JMdict_SenseRestrictedToReading';
  static const String senseSeeAlso = 'JMdict_SenseSeeAlso';

  static Set<String> get allTables => {
        entry,
        entryByKana,
        entryByEnglish,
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
        senseInfo,
        senseMisc,
        sensePOS,
        senseLanguageSource,
        senseRestrictedToKanji,
        senseRestrictedToReading,
        senseSeeAlso
      };
}

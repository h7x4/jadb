abstract class HousouKinshiYougoTableNames {
  static const String version = 'HousouKinshiYougo_Version';
  static const String word = 'HousouKinshiYougo_Word';
  static const String wordSense = 'HousouKinshiYougo_WordSense';
  static const String replacement = 'HousouKinshiYougo_Replacement';

  static Set<String> get allTables => {version, word, wordSense, replacement};
}

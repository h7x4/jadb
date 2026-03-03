abstract class KanjiVGTableNames {
  static const String version = 'KanjiVG_Version';
  static const String entry = 'KanjiVG_Entry';
  static const String path = 'KanjiVG_Path';
  static const String strokeNumber = 'KanjiVG_StrokeNumber';
  static const String pathGroup = 'KanjiVG_PathGroup';

  static Set<String> get allTables => {
    version,
    entry,
    path,
    strokeNumber,
    pathGroup,
  };
}

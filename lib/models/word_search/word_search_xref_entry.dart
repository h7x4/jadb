import 'package:jadb/models/word_search/word_search_result.dart';

/// A cross-reference entry from one word-result to another entry.
class WordSearchXrefEntry {
  /// The ID of the entry that this entry cross-references to.
  final int entryId;

  /// The base word of the cross-referenced entry.
  final String baseWord;

  /// The furigana of the cross-referenced entry, if any.
  final String? furigana;

  /// The index of the specific sense being cross-referenced, if any.
  /// If null, the cross-reference concerns the entire entry.
  final int? senseIndex;

  /// The result of the cross-reference, may or may not be included in the query.
  ///
  /// Be careful not to introduce circular references when using this field.
  final WordSearchResult? xrefResult;

  const WordSearchXrefEntry({
    required this.entryId,
    required this.baseWord,
    required this.furigana,
    this.senseIndex,
    required this.xrefResult,
  });

  Map<String, dynamic> toJson() => {
    'entryId': entryId,
    'baseWord': baseWord,
    'furigana': furigana,
    'senseIndex': senseIndex,
    'xrefResult': xrefResult?.toJson(),
  };

  factory WordSearchXrefEntry.fromJson(Map<String, dynamic> json) =>
      WordSearchXrefEntry(
        entryId: json['entryId'] as int,
        baseWord: json['baseWord'] as String,
        furigana: json['furigana'] as String?,
        senseIndex: json['senseIndex'] as int?,
        xrefResult: json['xrefResult'] != null
            ? WordSearchResult.fromJson(
                Map<String, dynamic>.from(json['xrefResult'] as Map),
              )
            : null,
      );
}

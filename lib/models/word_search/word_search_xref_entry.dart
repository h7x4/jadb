import 'package:jadb/models/word_search/word_search_result.dart';

/// A cross-reference entry from one word-result to another entry.
class WordSearchXrefEntry {
  /// The ID of the entry that this entry cross-references to.
  final int entryId;

  /// The base word of the cross-referenced entry.
  final String baseWord;

  /// The furigana of the cross-referenced entry, if any.
  final String? furigana;

  /// Whether the entryId was ambiguous during the creation of the
  /// database (and hence might be incorrect).
  final bool ambiguous;

  /// The result of the cross-reference, may or may not be included in the query.
  ///
  /// Be careful not to introduce circular references when using this field.
  final WordSearchResult? xrefResult;

  const WordSearchXrefEntry({
    required this.entryId,
    required this.ambiguous,
    required this.baseWord,
    required this.furigana,
    required this.xrefResult,
  });

  Map<String, dynamic> toJson() => {
    'entryId': entryId,
    'ambiguous': ambiguous,
    'baseWord': baseWord,
    'furigana': furigana,
    'xrefResult': xrefResult?.toJson(),
  };

  factory WordSearchXrefEntry.fromJson(Map<String, dynamic> json) =>
      WordSearchXrefEntry(
        entryId: json['entryId'] as int,
        ambiguous: json['ambiguous'] as bool,
        baseWord: json['baseWord'] as String,
        furigana: json['furigana'] as String?,
        xrefResult: json['xrefResult'] != null
            ? WordSearchResult.fromJson(
                Map<String, dynamic>.from(json['xrefResult'] as Map),
              )
            : null,
      );
}

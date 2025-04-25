/// A cross-reference entry from one word-result to another entry.
class WordSearchXrefEntry {
  /// The ID of the entry that this entry cross-references to.
  final int entryId;

  /// Whether the entryId was ambiguous during the creation of the
  /// database (and hence might be incorrect).
  final bool ambiguous;

  const WordSearchXrefEntry({
    required this.entryId,
    required this.ambiguous,
  });

  Map<String, dynamic> toJson() => {
        'entryId': entryId,
        'ambiguous': ambiguous,
      };

  factory WordSearchXrefEntry.fromJson(Map<String, dynamic> json) =>
      WordSearchXrefEntry(
        entryId: json['entryId'] as int,
        ambiguous: json['ambiguous'] as bool,
      );
}

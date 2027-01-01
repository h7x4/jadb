class HousouKinshiYougoWord {
  final String word;
  final String reading;
  final String wordClass;

  const HousouKinshiYougoWord({
    required this.word,
    required this.reading,
    required this.wordClass,
  });

  @override
  String toString() => '$word ($reading)';
}

class HousouKinshiYougoItem {
  final HousouKinshiYougoWord word;
  final List<HousouKinshiYougoWord> replacements;
  final String? notes;

  const HousouKinshiYougoItem({
    required this.word,
    required this.replacements,
    this.notes,
  });
}

class JMdictMatch {
  final int entryId;

  /// The `orderNum`s of the senses the word refers to, empty if not specified.
  final List<int> senses;

  const JMdictMatch(this.entryId, {
    this.senses = const [],
  });
}

class ResolvedHousouKinshiYougoItem {
  final HousouKinshiYougoItem item;
  final JMdictMatch? match;

  /// The entry IDs for each of the item's replacements
  final List<int?> replacementEntryIds;

  const ResolvedHousouKinshiYougoItem({
    required this.item,
    required this.match,
    required this.replacementEntryIds,
  });
}

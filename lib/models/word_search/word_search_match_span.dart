enum WordSearchMatchSpanType { kanji, kana, sense }

/// A span of a word search result that corresponds to a match for a kanji, kana, or sense.
class WordSearchMatchSpan {
  /// Which subtype of the word search result this span corresponds to - either a kanji, a kana, or a sense.
  final WordSearchMatchSpanType spanType;

  /// The index of the kanji/kana/sense in the word search result that this span corresponds to.
  final int index;

  /// When matching a 'sense', this is the index of the English definition in that sense that this span corresponds to. Otherwise, this is always 0.
  final int subIndex;

  /// The start of the span (inclusive)
  final int start;

  /// The end of the span (inclusive)
  final int end;

  WordSearchMatchSpan({
    required this.spanType,
    required this.index,
    required this.start,
    required this.end,
    this.subIndex = 0,
  });

  @override
  String toString() {
    return 'WordSearchMatchSpan(spanType: $spanType, index: $index, start: $start, end: $end)';
  }

  Map<String, Object?> toJson() => {
    'spanType': spanType.toString().split('.').last,
    'index': index,
    'subIndex': subIndex,
    'start': start,
    'end': end,
  };

  factory WordSearchMatchSpan.fromJson(Map<String, dynamic> json) =>
      WordSearchMatchSpan(
        spanType: WordSearchMatchSpanType.values.firstWhere(
          (e) => e.toString().split('.').last == json['spanType'],
        ),
        index: json['index'] as int,
        subIndex: json['subIndex'] as int? ?? 0,
        start: json['start'] as int,
        end: json['end'] as int,
      );

  @override
  int get hashCode => Object.hash(spanType, index, subIndex, start, end);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordSearchMatchSpan &&
        other.spanType == spanType &&
        other.index == index &&
        other.subIndex == subIndex &&
        other.start == start &&
        other.end == end;
  }
}

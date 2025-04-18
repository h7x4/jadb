import 'package:equatable/equatable.dart';

class KanjiSearchRadical extends Equatable {
  /// The radical symbol.
  final String symbol;

  /// The radical forms used in this kanji.
  final List<String> forms;

  /// The meaning of the radical.
  final String meaning;

  // ignore: public_member_api_docs
  const KanjiSearchRadical({
    required this.symbol,
    this.forms = const [],
    required this.meaning,
  });

  @override
  List<Object> get props => [
        symbol,
        forms,
        meaning,
      ];

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'forms': forms,
        'meaning': meaning,
      };

  factory KanjiSearchRadical.fromJson(Map<String, dynamic> json) {
    return KanjiSearchRadical(
      symbol: json['symbol'] as String,
      forms: (json['forms'] as List).map((e) => e as String).toList(),
      meaning: json['meaning'] as String,
    );
  }
}

import 'package:equatable/equatable.dart';

class KanjiSearchRadical extends Equatable {
  /// The radical symbol.
  final String symbol;

  /// The names of this radical.
  ///
  /// Each name might refer to a specific form of the radical.
  final List<String> names;

  /// The radical forms used in this kanji.
  ///
  /// (e.g. "亻" for "人", "氵" for "水")
  final List<String> forms;

  /// The meanings of the radical.
  final List<String> meanings;

  // ignore: public_member_api_docs
  const KanjiSearchRadical({
    required this.symbol,
    required this.names,
    required this.forms,
    required this.meanings,
  });

  @override
  List<Object> get props => [
        symbol,
        this.names,
        forms,
        meanings,
      ];

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'names': names,
        'forms': forms,
        'meanings': meanings,
      };

  factory KanjiSearchRadical.fromJson(Map<String, dynamic> json) {
    return KanjiSearchRadical(
      symbol: json['symbol'] as String,
      names: (json['names'] as List).map((e) => e as String).toList(),
      forms: (json['forms'] as List).map((e) => e as String).toList(),
      meanings: (json['meanings'] as List).map((e) => e as String).toList(),
    );
  }
}

import 'package:equatable/equatable.dart';

import 'kanjivg_path.dart';
import 'kanjivg_path_group.dart';

/// A full KanjiVG entry for a single character.
class KanjiVGEntry extends Equatable {
  /// The kanji or character this entry belongs to.
  final String character;

  /// All stroke paths in drawing order.
  ///
  /// Each path includes the rendered position of its stroke label.
  final List<KanjiVGPath> paths;

  /// The hierarchical group structure of the entry.
  ///
  /// These are not really used in mugiten at the moment, so querying them is optional.
  final List<KanjiVGPathGroup>? pathGroups;

  KanjiVGEntry({
    required this.character,
    this.paths = const [],
    this.pathGroups = const [],
  }) : assert(
         paths.isEmpty ||
             (paths.first.pathId == 1 &&
                 paths.last.pathId == paths.length &&
                 paths.every((p) => p.pathId > 0)),
         'Paths must be listed in a strictly growing order without holes, starting from pathId 1.',
       );

  @override
  List<Object?> get props => [character, paths, pathGroups];

  Map<String, dynamic> toJson() => {
    'character': character,
    'paths': paths.map((e) => e.toJson()).toList(),
    'pathGroups': pathGroups?.map((e) => e.toJson()).toList(),
  };

  factory KanjiVGEntry.fromJson(Map<String, dynamic> json) => KanjiVGEntry(
    character: json['character'] as String,
    paths: ((json['paths'] as List<dynamic>?) ?? const [])
        .map((e) => KanjiVGPath.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    pathGroups: ((json['pathGroups'] as List<dynamic>?))
        ?.map(
          (e) => KanjiVGPathGroup.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
  );
}

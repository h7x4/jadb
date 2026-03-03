import 'package:equatable/equatable.dart';
import 'package:jadb/models/kanjivg/kanjivg_path.dart';

import 'kanjivg_path_group_position.dart';
import 'kanjivg_radical.dart';

/// A hierarchical path-group from a KanjiVG entry.
class KanjiVGPathGroup extends Equatable {
  /// The path-group id within the entry.
  final int groupId;

  /// The paths directly contained in this group, in drawing order.
  final List<KanjiVGPath> paths;

  /// Nested child groups.
  final List<KanjiVGPathGroup> children;

  /// The value of the `kvg:element` attribute, if present.
  final String? element;

  /// The original element before simplification, if present.
  final String? original;

  /// Relative position of the group inside the character layout.
  final KanjiVGPathGroupPosition? position;

  /// Radical classification for the group.
  final KanjiVGRadical? radical;

  /// Part number for repeated elements, if present.
  final int? part;

  KanjiVGPathGroup({
    required this.groupId,
    this.paths = const [],
    this.children = const [],
    this.element,
    this.original,
    this.position,
    this.radical,
    this.part,
  }) : assert(
         groupId >= 0,
         'groupId must be a non-negative integer. Found $groupId.',
       ),
       assert(
         paths.isEmpty ||
             paths.fold<int>(
                   0,
                   (previousMax, path) => path.pathId > previousMax
                       ? path.pathId
                       : throw ArgumentError(
                           'Paths must be listed in a strictly growing order without holes. Found pathId ${path.pathId} after $previousMax.',
                         ),
                 ) ==
                 paths.lastOrNull?.pathId,
       );

  @override
  List<Object?> get props => [
    groupId,
    paths,
    children,
    element,
    original,
    position,
    radical,
    part,
  ];

  Map<String, dynamic> toJson() => {
    'groupId': groupId,
    'paths': paths.map((e) => e.toJson()).toList(),
    'children': children.map((e) => e.toJson()).toList(),
    'element': element,
    'original': original,
    'position': position?.toJson(),
    'radical': radical?.toJson(),
    'part': part,
  };

  factory KanjiVGPathGroup.fromJson(
    Map<String, dynamic> json,
  ) => KanjiVGPathGroup(
    groupId: json['groupId'] as int,
    paths: ((json['paths'] as List<dynamic>?) ?? const [])
        .map((e) => KanjiVGPath.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    children: ((json['children'] as List<dynamic>?) ?? const [])
        .map(
          (e) => KanjiVGPathGroup.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
    element: json['element'] as String?,
    original: json['original'] as String?,
    position: KanjiVGPathGroupPosition.fromJson(json['position']),
    radical: KanjiVGRadical.fromJson(json['radical']),
    part: json['part'] as int?,
  );
}

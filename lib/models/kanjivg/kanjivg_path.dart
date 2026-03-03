import 'package:equatable/equatable.dart';

/// A stroke path from a KanjiVG entry.
class KanjiVGPath extends Equatable {
  /// The path id within the KanjiVG entry.
  final int pathId;

  /// The optional KanjiVG stroke type.
  final String? type;

  /// The raw SVG `d` path string.
  final String svgPath;

  /// The x-coordinate of the rendered stroke-label position.
  final double labelX;

  /// The y-coordinate of the rendered stroke-label position.
  final double labelY;

  KanjiVGPath({
    required this.pathId,
    required this.type,
    required this.svgPath,
    required this.labelX,
    required this.labelY,
  }) : assert(pathId > 0, 'pathId must be a positive integer. Found $pathId.'),
       assert(svgPath.isNotEmpty, 'svgPath cannot be empty.'),
       assert(
         labelX.isFinite,
         'labelX must be a finite number. Found $labelX.',
       ),
       assert(
         labelY.isFinite,
         'labelY must be a finite number. Found $labelY.',
       );

  @override
  List<Object?> get props => [pathId, type, svgPath, labelX, labelY];

  Map<String, dynamic> toJson() => {
    'pathId': pathId,
    'type': type,
    'svgPath': svgPath,
    'labelX': labelX,
    'labelY': labelY,
  };

  factory KanjiVGPath.fromJson(Map<String, dynamic> json) => KanjiVGPath(
    pathId: json['pathId'] as int,
    type: json['type'] as String?,
    svgPath: json['svgPath'] as String,
    labelX: (json['labelX'] as num).toDouble(),
    labelY: (json['labelY'] as num).toDouble(),
  );
}

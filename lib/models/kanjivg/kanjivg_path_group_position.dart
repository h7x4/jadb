/// Relative position tags used by KanjiVG path-groups.
///
/// In the original SVG files these come from the `kvg:position` attribute.
/// The database stores the normalized enum name, while [svgValue] contains the
/// raw KanjiVG attribute value.
enum KanjiVGPathGroupPosition {
  upperA(svgValue: '⿵A'),
  upperB(svgValue: '⿵B'),
  lower1(svgValue: '⿶1'),
  lower2(svgValue: '⿶2'),
  bottom(svgValue: 'bottom'),
  kamae(svgValue: 'kamae'),
  kamaec(svgValue: 'kamaec'),
  left(svgValue: 'left'),
  middle(svgValue: 'middle'),
  nyo(svgValue: 'nyo'),
  nyoc(svgValue: 'nyoc'),
  right(svgValue: 'right'),
  tare(svgValue: 'tare'),
  tarec(svgValue: 'tarec'),
  top(svgValue: 'top');

  final String svgValue;

  const KanjiVGPathGroupPosition({required this.svgValue});

  /// Parses either the normalized enum name stored in the database/JSON, or
  /// the raw KanjiVG SVG attribute value.
  static KanjiVGPathGroupPosition fromString(String value) => values.firstWhere(
    (e) => e.name == value || e.svgValue == value,
    orElse: () => throw Exception('Unknown position: $value'),
  );

  static KanjiVGPathGroupPosition? fromNullableString(String? value) =>
      value == null ? null : fromString(value);

  Object? toJson() => name;

  static KanjiVGPathGroupPosition? fromJson(Object? json) =>
      fromNullableString(json as String?);
}

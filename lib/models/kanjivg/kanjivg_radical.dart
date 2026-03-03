/// Radical classification tags used by KanjiVG path-groups.
enum KanjiVGRadical {
  general,
  jis,
  nelson,
  tradit;

  static KanjiVGRadical fromString(String value) => values.firstWhere(
    (e) => e.name == value,
    orElse: () => throw Exception('Unknown radical: $value'),
  );

  static KanjiVGRadical? fromNullableString(String? value) =>
      value == null ? null : fromString(value);

  Object? toJson() => name;

  static KanjiVGRadical? fromJson(Object? json) =>
      fromNullableString(json as String?);
}

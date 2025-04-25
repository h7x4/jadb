/// Kanji info tags from JMdict
///
/// See https://www.edrdg.org/jmwsgi/edhelp.py#kw_kinf
enum JMdictKanjiInfo {
  ateji(id: 'ateji', description: 'ateji (phonetic) reading'),
  iK(id: 'iK', description: 'word containing irregular kanji usage'),
  ik(id: 'ik', description: 'word containing irregular kana usage'),
  io(id: 'io', description: 'irregular okurigana usage'),
  oK(id: 'oK', description: 'word containing out-dated kanji or kanji usage'),
  rK(id: 'rK', description: 'rarely-used kanji form'),
  sK(id: 'sK', description: 'search-only kanji form');

  final String id;
  final String description;

  const JMdictKanjiInfo({
    required this.id,
    required this.description,
  });

  static JMdictKanjiInfo fromId(String id) =>
      JMdictKanjiInfo.values.firstWhere(
        (e) => e.id == id,
        orElse: () => throw Exception('Unknown id: $id'),
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'description': description,
      };

  static JMdictKanjiInfo fromJson(Map<String, Object?> json) =>
      JMdictKanjiInfo.values.firstWhere(
        (e) => e.id == json['id'],
        orElse: () => throw Exception('Unknown id: ${json['id']}'),
      );
}

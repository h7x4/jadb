import 'package:jadb/_data_ingestion/housou-kinshi-yougo/objects.dart';
import 'package:xml/xml.dart';

HousouKinshiYougoWord _parseWord(XmlElement word) => HousouKinshiYougoWord(
  word: word.innerText,
  reading: word.getAttribute('reading')!,
  wordClass: word.getAttribute('wordClass')!,
);

List<HousouKinshiYougoItem> parseHousouKinshiYougoData(XmlElement root) => [
  for (final item in root.findElements('dirtyWord'))
    HousouKinshiYougoItem(
      word: _parseWord(item.getElement('word')!),
      replacements: [
        for (final word
            in item.getElement('replaceWordList')?.findElements('word') ??
                const <XmlElement>[])
          _parseWord(word),
      ],
      notes: switch (item.getElement('notes')?.innerText.trim()) {
        null || '' => null,
        final notes => notes,
      },
    ),
];

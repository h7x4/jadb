import 'package:jadb/_data_ingestion/jmdict/objects.dart';
import 'package:xml/xml.dart';

/// parse priority values from r_ele and k_ele xml elements
///
/// source: http://www.edrdg.org/jmwsgi/edhelp.py?sid=#kw_freq
List<int?> getPriorityValues(XmlElement e, String prefix) {
  int? news, ichi, spec, gai, nf;
  for (final pri in e.findElements('${prefix}_pri')) {
    final txt = pri.innerText;
    if (txt.startsWith('news')) {
      news = int.parse(txt.substring(4));
    } else if (txt.startsWith('ichi')) {
      ichi = int.parse(txt.substring(4));
    } else if (txt.startsWith('spec')) {
      spec = int.parse(txt.substring(4));
    } else if (txt.startsWith('gai')) {
      gai = int.parse(txt.substring(3));
    } else if (txt.startsWith('nf')) {
      nf = int.parse(txt.substring(2));
    }
  }
  return [news, ichi, spec, gai, nf];
}

// source: www.edrdg.org/jmwsgi/edhelp.py?sid=#syn_xref
XRefParts parseXrefParts(String s) {
  final parts = s.split('・');
  late final XRefParts result;
  switch (parts.length) {
    case 1:
      result = parts[0].contains(kanaRegex)
          ? XRefParts(readingRef: parts[0])
          : XRefParts(kanjiRef: parts[0]);
      break;

    case 2:
      if (int.tryParse(parts[1]) != null) {
        if (parts[0].contains(kanaRegex)) {
          result = XRefParts(
            readingRef: parts[0],
            senseOrderNum: int.parse(parts[1]),
          );
        } else {
          result = XRefParts(
            kanjiRef: parts[0],
            senseOrderNum: int.parse(parts[1]),
          );
        }
      } else {
        result = XRefParts(kanjiRef: parts[0], readingRef: parts[1]);
      }
      break;

    case 3:
      result = XRefParts(
        kanjiRef: parts[0],
        readingRef: parts[1],
        senseOrderNum: int.parse(parts[2]),
      );
      break;

    default:
      result = XRefParts();
      break;
  }

  return result;
}

List<Entry> parseJMDictData(XmlElement root) {
  final List<Entry> entries = [];

  for (final entry in root.childElements) {
    final entryId = int.parse(entry.findElements('ent_seq').first.innerText);

    final List<KanjiElement> kanjiEls = [];
    final List<ReadingElement> readingEls = [];
    final List<Sense> senses = [];

    for (final (orderNum, kEle) in entry.findElements('k_ele').indexed) {
      assert(
        orderNum < 100,
        'Entry $entryId has more than 100 kanji elements, which will break the elementId generation logic.',
      );
      final elementId = entryId * 100 + orderNum;

      final kePri = getPriorityValues(kEle, 'ke');

      kanjiEls.add(
        KanjiElement(
          elementId: elementId,
          info: kEle
              .findElements('ke_inf')
              .map((e) => e.innerText.substring(1, e.innerText.length - 1))
              .toList(),
          reading: kEle.findElements('keb').first.innerText,
          news: kePri[0],
          ichi: kePri[1],
          spec: kePri[2],
          gai: kePri[3],
          nf: kePri[4],
        ),
      );
    }

    for (final (orderNum, rEle) in entry.findElements('r_ele').indexed) {
      assert(
        orderNum < 100,
        'Entry $entryId has more than 100 readings, which will break the elementId generation logic.',
      );
      final elementId = 1_000_000_000 + entryId * 100 + orderNum;

      final rePri = getPriorityValues(rEle, 're');
      final readingDoesNotMatchKanji = rEle
          .findElements('re_nokanji')
          .isNotEmpty;

      readingEls.add(
        ReadingElement(
          elementId: elementId,
          readingDoesNotMatchKanji: readingDoesNotMatchKanji,
          info: rEle
              .findElements('re_inf')
              .map((e) => e.innerText.substring(1, e.innerText.length - 1))
              .toList(),
          restrictions: rEle
              .findElements('re_restr')
              .map((e) => e.innerText)
              .toList(),
          reading: rEle.findElements('reb').first.innerText,
          news: rePri[0],
          ichi: rePri[1],
          spec: rePri[2],
          gai: rePri[3],
          nf: rePri[4],
        ),
      );
    }

    for (final (orderNum, sense) in entry.findElements('sense').indexed) {
      assert(
        orderNum < 100,
        'Entry $entryId has more than 100 senses, which will break the senseId generation logic.',
      );
      final senseId = entryId * 100 + orderNum;

      final result = Sense(
        senseId: senseId,
        restrictedToKanji: sense
            .findElements('stagk')
            .map((e) => e.innerText)
            .toList(),
        restrictedToReading: sense
            .findElements('stagr')
            .map((e) => e.innerText)
            .toList(),
        pos: sense
            .findElements('pos')
            .map((e) => e.innerText.substring(1, e.innerText.length - 1))
            .toList(),
        misc: sense
            .findElements('misc')
            .map((e) => e.innerText.substring(1, e.innerText.length - 1))
            .toList(),
        dialects: sense
            .findElements('dial')
            .map((e) => e.innerText.substring(1, e.innerText.length - 1))
            .toList(),
        info: sense.findElements('s_inf').map((e) => e.innerText).toList(),
        languageSource: sense
            .findElements('lsource')
            .map(
              (e) => LanguageSource(
                language: e.getAttribute('xml:lang') ?? 'eng',
                phrase: e.innerText.isNotEmpty ? e.innerText : null,
                fullyDescribesSense: e.getAttribute('ls_type') == 'part',
                constructedFromSmallerWords: e.getAttribute('ls_wasei') == 'y',
              ),
            )
            .toList(),
        glossary: sense
            .findElements('gloss')
            .map(
              (e) => Glossary(
                language: e.getAttribute('xml:lang') ?? 'eng',
                phrase: e.innerText,
                type: e.getAttribute('g_type'),
              ),
            )
            .toList(),
        antonyms: sense
            .findElements('ant')
            .map((e) => parseXrefParts(e.innerText))
            .toList(),
        seeAlso: sense
            .findElements('xref')
            .map((e) => parseXrefParts(e.innerText))
            .toList(),
      );

      if (result.isEmpty) {
        print(
          'WARNING: Sense $senseId for entry $entryId is empty, '
          'kanji: ${kanjiEls.map((e) => e.reading).join(', ')}, '
          'reading: ${readingEls.map((e) => e.reading).join(', ')}',
        );
      } else {
        senses.add(result);
      }
    }

    entries.add(
      Entry(
        entryId: entryId,
        kanji: kanjiEls,
        readings: readingEls,
        senses: senses,
      ),
    );
  }

  return entries;
}

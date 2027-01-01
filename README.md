[![built with nix](https://builtwithnix.org/badge.svg)](https://builtwithnix.org)

[Latest coverage report](https://www.pvv.ntnu.no/~oysteikt/gitea/jadb/main/coverage/report/)

# jadb

An SQLite database of open source Japanese dictionary data, bundled with a Dart library for searching it.
This is the backend of the [mugiten][mugiten] dictionary app.

jadb compiles several dictionary sources (see [Sources](#sources)) into a single database. Cross-references
between the sources are resolved and added at build time, so you get links between the various sources.
The library provides:

- **Word search**: Fuzzy Japanese and English queries, results ranked by word frequency
- **Kanji search**: KANJIDIC2 data, radicals, and KanjiVG stroke data
- **Radical search**: look up kanji by their components
- **Lemmatizer** (experimental): deconjugate words back to their dictionary form

## Building the database

```sh
nix build git+https://git.pvv.ntnu.no/mugiten/jadb # -> result/jadb.sqlite
```

The source data is pinned through [mugiten/datasources](https://git.pvv.ntnu.no/mugiten/datasources), so the
build is reproducible. Use `.#database-wal` for a copy with write-ahead logging enabled (note that this needs
to be copied outside the nix store before use)

You may also find prebuilt versions of the database from CI.

## Usage

### CLI

The CLI is an easy way to run adhoc queries without compiling debug builds of [mugiten][mugiten]

```sh
nix run git+https://git.pvv.ntnu.no/mugiten/jadb -- query-word 食べる
nix run git+https://git.pvv.ntnu.no/mugiten/jadb -- query-kanji 食
nix run git+https://git.pvv.ntnu.no/mugiten/jadb -- lemmatize -w 食べさせられない
```

`query-word` takes `--json`, `--page` and `--pageSize`.

### Dart library

```yaml
dependencies:
  jadb:
    git:
      url: https://git.pvv.ntnu.no/mugiten/jadb.git
```

```dart
import 'package:jadb/search.dart';

final results = await db.jadbSearchWord('たべる');
final kanji = await db.jadbSearchKanji('食');
```

The search functions are extension methods on `DatabaseExecutor` from
[sqflite_common](https://pub.dev/packages/sqflite_common).

> [!IMPORTANT]
> The schema uses the `normalize_jp()` SQL function for its indices,
> you will need to install [tamerye](https://git.pvv.ntnu.no/mugiten/tamerye).
> You may use `.#tamerye-sqlite` from the nix flake.

## Sources

| Source              | URL                                                    | License       |
|---------------------|--------------------------------------------------------|---------------|
| JMdict              | https://www.edrdg.org/jmdict/j_jmdict.html             | EDRDG licence |
| KANJIDIC2           | https://www.edrdg.org/kanjidic/kanjd2index_legacy.html | EDRDG licence |
| RADKFILE/KRADFILE   | https://www.edrdg.org/krad/kradinf.html                | EDRDG licence |
| KanjiVG             | https://kanjivg.tagaini.net/                           | CC BY-SA 3.0  |
| Tanos JLPT levels   | https://www.tanos.co.uk/jlpt/                          |               |
| 放送禁止用語一覧       | https://monoroch.net/kinshi/                           |               |
| Kangxi radicals     | https://ctext.org/kangxi-zidian                        |               |

## Documentation

See [docs/overview.md](./docs/overview.md) for various development documentation.

## License

The code is MIT licensed. The data comes from the sources above and keeps its original licenses.

[mugiten]: https://git.pvv.ntnu.no/mugiten/mugiten

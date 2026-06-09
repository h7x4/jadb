import './search/english_word_search.dart';
import './search/japanese_word_search.dart';
import 'search/japanese_word_search_fuzzy.dart';

Future<void> main() async {
  await EnglishWordSearchBenchmark.main();
  await JapaneseWordSearchBenchmark.main();
  await JapaneseWordSearchBenchmarkFuzzy.main();
}

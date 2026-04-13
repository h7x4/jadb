import './search/english_word_search.dart';
import './search/japanese_word_search.dart';

Future<void> main() async {
  await EnglishWordSearchBenchmark.main();
  await JapaneseWordSearchBenchmark.main();
}

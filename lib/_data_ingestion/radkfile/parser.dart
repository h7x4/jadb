import 'dart:io';

Iterable<String> parseRADKFILEBlocks(File radkfile) {
  final String content = File('data/tmp/radkfile_utf8').readAsStringSync();

  final Iterable<String> blocks = content
      .replaceAll(RegExp(r'^#.*$'), '')
      .split(r'$')
      .skip(2);

  return blocks;
}

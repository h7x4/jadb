import 'dart:io';

Iterable<String> parseRADKFILEBlocks(File radkfile) {
  final String content = radkfile.readAsStringSync();

  final Iterable<String> blocks = content
      .replaceAll(RegExp(r'^#.*$'), '')
      .split(r'$')
      .skip(2);

  return blocks;
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Kural: dilim-14 kabul kriteri 4, K1: müşterinin gördüğü metinde "salon"
// geçmez, "işletme" yazılır. Yorumlar ile sınıf, değişken ve dosya adları
// kapsam dışıdır; yalnız metin dizgileri denetlenir.
void main() {
  final literal = RegExp(
    r"'(?:[^'\\]|\\.)*'"
    '|'
    r'"(?:[^"\\]|\\.)*"',
  );
  final word = RegExp(
    r'(?<![\p{L}\d_./\-${(])[Ss]alon\p{Ll}*(?![\p{L}\d_\-./:])',
    unicode: true,
  );

  test('metinlerde "salon" sözü geçmez', () {
    final files = [Directory('lib'), Directory('../../packages/omvila_ui/lib')]
        .expand((dir) => dir.listSync(recursive: true))
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    expect(files.length, greaterThan(50));

    final hits = [
      for (final file in files)
        for (final line in file.readAsLinesSync())
          if (!line.trimLeft().startsWith(RegExp('//|import |export ')))
            for (final match in literal.allMatches(line))
              if (word.hasMatch(match[0]!)) '${file.path}: ${line.trim()}',
    ];

    expect(hits, isEmpty);
  });
}

/// Özel ada Türkçe ekler (docs/standartlar/bildirimler.md § ek uyumu: sabit
/// "'nin" veya "'te" yazılmaz). Web karşılığı web/rezervasyon/src/lib/suffix.ts
/// (`withLocative`).
library;

const _vowels = 'aeıioöuü';

/// Türkçe küçük harf: "I" → "ı", "İ" → "i" (Dart `toLowerCase` dile duyarsız).
String _lowerTr(String s) =>
    s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

String? _lastVowel(String word) {
  for (final char in word.split('').reversed) {
    if (_vowels.contains(char)) {
      return char;
    }
  }

  return null;
}

String _highVowel(String vowel) => switch (vowel) {
  'a' || 'ı' => 'ı',
  'e' || 'i' => 'i',
  'o' || 'u' => 'u',
  _ => 'ü',
};

/// Adın son sözcüğüne iyelik (tamlayan) eki: "Kuaför Defne" → "Kuaför
/// Defne'nin", "Spa Moda" → "Spa Moda'nın", "Salon Nur" → "Salon Nur'un".
/// Son sözcük harfle bitmiyorsa veya ünlüsü yoksa (kısaltma, sayı) `null`:
/// çağıran eksiz bir cümle kurar.
String? withGenitive(String name) {
  final trimmed = name.trim();
  final word = _lowerTr(trimmed.split(RegExp(r'\s+')).last);
  if (word.isEmpty || !RegExp(r'\p{L}$', unicode: true).hasMatch(word)) {
    return null;
  }

  final vowel = _lastVowel(word);
  if (vowel == null) {
    return null;
  }

  final buffer = _vowels.contains(word[word.length - 1]) ? 'n' : '';
  return "$trimmed'$buffer${_highVowel(vowel)}n";
}

const _voiceless = 'fstkçşhp';

/// Adın son sözcüğüne ayrılma eki: "Kadıköy" → "Kadıköy'den", "Beşiktaş" →
/// "Beşiktaş'tan", "Moda" → "Moda'dan" (web: `withAblative`,
/// packages/ui-web/src/format/name-suffix.ts). Son sözcük sayı veya büyük
/// harfli kısaltmaysa `null`. Dar ünlüyle (ı, i, u, ü) bitip üç ve daha çok
/// heceliyse de `null`: iyelikli bileşik ad olabilir ve "n" kaynaştırması
/// alır ("Nişantaşı'ndan"); çağıran eksiz bir metin kurar.
String? withAblative(String name) {
  final trimmed = name.trim();
  final original = trimmed.split(RegExp(r'\s+')).last;
  if (original.length > 1 &&
      original == original.replaceAll('i', 'İ').toUpperCase()) {
    return null;
  }

  final word = _lowerTr(original);
  if (word.isEmpty || !RegExp(r'\p{L}$', unicode: true).hasMatch(word)) {
    return null;
  }

  final vowel = _lastVowel(word);
  if (vowel == null) {
    return null;
  }

  final last = word[word.length - 1];
  final syllables = word.split('').where(_vowels.contains).length;
  if ('ıiuü'.contains(last) && syllables >= 3) {
    return null;
  }

  final consonant = _voiceless.contains(last) ? 't' : 'd';
  return "$trimmed'$consonant${'aıou'.contains(vowel) ? 'an' : 'en'}";
}

const _yearUnits = [
  '',
  'bir',
  'iki',
  'üç',
  'dört',
  'beş',
  'altı',
  'yedi',
  'sekiz',
  'dokuz',
];
const _yearTens = [
  '',
  'on',
  'yirmi',
  'otuz',
  'kırk',
  'elli',
  'altmış',
  'yetmiş',
  'seksen',
  'doksan',
];

/// Yılla biten metne ayrılma eki, yılın okunuşuna göre: "20 Kasım 2026" →
/// "20 Kasım 2026'dan", "2027" → "2027'den" (web: `withYearSuffix`).
String withYearAblative(String text) {
  final year = int.parse(RegExp(r'\d{4}$').firstMatch(text)!.group(0)!);
  final word = switch (year) {
    _ when year % 10 != 0 => _yearUnits[year % 10],
    _ when year % 100 != 0 => _yearTens[year % 100 ~/ 10],
    _ when year % 1000 != 0 => 'yüz',
    _ => 'bin',
  };
  final consonant = _voiceless.contains(word[word.length - 1]) ? 't' : 'd';
  final back = 'aıou'.contains(_lastVowel(word)!);
  return "$text'$consonant${back ? 'an' : 'en'}";
}

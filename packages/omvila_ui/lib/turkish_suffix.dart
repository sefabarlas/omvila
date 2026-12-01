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

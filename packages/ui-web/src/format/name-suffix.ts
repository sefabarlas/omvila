// Özel ada Türkçe ekler (docs/standartlar/bildirimler.md § ek uyumu: sabit "'nin" veya "'den" yazılmaz). Ek, son
// sözcüğün son ünlüsüne ve son sesine uyar; kesme işaretiyle ayrılır, ünsüz yumuşaması yapılmaz (TDK). Mobil karşılığı
// packages/omvila_ui/lib/turkish_suffix.dart (withGenitive), bulunma eki web/rezervasyon/src/lib/suffix.ts.

const vowels = 'aeıioöuü';
const backVowels = 'aıou';
const voiceless = 'fstkçşhp';

/**
 * Adın son sözcüğü küçük harfle; harfle bitmiyorsa, ünlüsü yoksa veya büyük harfli kısaltmaysa ("AVM", harf harf
 * okunur) null.
 */
function lastWord(name: string): { word: string; vowel: string } | null {
  const original = name.trim().split(/\s+/).at(-1) ?? '';
  if (original.length > 1 && original === original.toLocaleUpperCase('tr-TR')) {
    return null;
  }

  const word = original.toLocaleLowerCase('tr-TR');
  const vowel = Array.from(word)
    .reverse()
    .find((char) => vowels.includes(char));
  if (!/\p{L}$/u.test(word) || vowel === undefined) {
    return null;
  }

  return { word, vowel };
}

function highVowel(vowel: string): string {
  if ('aı'.includes(vowel)) {
    return 'ı';
  }

  if ('ei'.includes(vowel)) {
    return 'i';
  }

  return 'ou'.includes(vowel) ? 'u' : 'ü';
}

/**
 * İlgi (tamlayan) eki: "Defne Kaya" → "Defne Kaya'nın", "Mert Demir" → "Mert Demir'in", "Zeynep Aksoy" →
 * "Zeynep Aksoy'un". Son sözcük sayı veya kısaltmaysa null: çağıran eksiz bir cümle kurar.
 */
export function withGenitive(name: string): string | null {
  const last = lastWord(name);
  if (!last) {
    return null;
  }

  const buffer = vowels.includes(last.word.at(-1) ?? '') ? 'n' : '';
  return `${name.trim()}'${buffer}${highVowel(last.vowel)}n`;
}

/**
 * Ayrılma eki: "Kadıköy" → "Kadıköy'den", "Beşiktaş" → "Beşiktaş'tan", "Moda" → "Moda'dan". Son sözcük sayı veya
 * kısaltmaysa null: çağıran eksiz bir metin kurar. Son sözcük dar ünlüyle (ı, i, u, ü) bitip üç ve daha çok heceliyse de
 * null: iyelik ekiyle biten bileşik ad olabilir ve "n" kaynaştırması alır ("Nişantaşı'ndan", "Caddesi'nden"); kural
 * bunu ayırt edemez.
 */
export function withAblative(name: string): string | null {
  const last = lastWord(name);
  if (!last) {
    return null;
  }

  const syllables = Array.from(last.word).filter((char) => vowels.includes(char)).length;
  if ('ıiuü'.includes(last.word.at(-1) ?? '') && syllables >= 3) {
    return null;
  }

  const consonant = voiceless.includes(last.word.at(-1) ?? '') ? 't' : 'd';
  return `${name.trim()}'${consonant}${backVowels.includes(last.vowel) ? 'an' : 'en'}`;
}

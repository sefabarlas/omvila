// Kişinin kendi yazdığı ad soyad (alan-modeli.md § User, T-130; sözleşme
// SignupRequest.ownerFullName, MyProfileUpdate.fullName). Kurallar
// packages/ui-web/src/format/name.ts ve sunucudaki Identity `PersonName` ile
// aynıdır: tek değer, ad ve soyad ayrılmaz.

/// En kısa ad (boşluklar teke indikten sonra).
const int personNameMinLength = 2;

/// En uzun ad.
const int personNameMaxLength = 120;

/// Ad hatası; sunucunun `errors.fullName` kodlarıyla aynı.
enum PersonNameError {
  /// Boş.
  required('required'),

  /// Tek harf.
  tooShort('too_short'),

  /// 120 karakterden uzun.
  tooLong('too_long'),

  /// Rakam veya izin verilmeyen işaret.
  invalidFormat('invalid_format');

  const PersonNameError(this.code);

  /// Sunucudaki kod.
  final String code;

  /// Sunucu kodundan; bilinmeyen kod `null`.
  static PersonNameError? fromCode(String code) {
    for (final e in values) {
      if (e.code == code) {
        return e;
      }
    }

    return null;
  }
}

// Latin harfleri (Türkçe dahil; U+00C0–U+024F, × ve ÷ hariç), kesme işareti
// (' ve ’), tire ve boşluk; harfle başlar.
final _pattern = RegExp(
  r'^[A-Za-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u024F]'
  r"[A-Za-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u024F'\u2019 -]*$",
);

// Dart'ta Unicode NFC yok; Türkçe klavyelerin ayrık yazabildiği harfler
// (temel harf + birleşen işaret) birleşik biçime çevrilir.
const _compose = {
  'Ç': 'Ç',
  'ç': 'ç',
  'Ş': 'Ş',
  'ş': 'ş',
  'Ğ': 'Ğ',
  'ğ': 'ğ',
  'Ö': 'Ö',
  'ö': 'ö',
  'Ü': 'Ü',
  'ü': 'ü',
  'İ': 'İ',
  'Â': 'Â',
  'â': 'â',
  'Î': 'Î',
  'î': 'î',
  'Û': 'Û',
  'û': 'û',
};

/// Baştaki ve sondaki boşluk kırpılır, aradaki boşluk dizileri tek boşluğa
/// iner: "  Alya   Kaya " → "Alya Kaya".
String normalizePersonName(String value) {
  var name = value;
  for (final entry in _compose.entries) {
    name = name.replaceAll(entry.key, entry.value);
  }

  return name.trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Yazılan adın hatası; geçerliyse `null`.
PersonNameError? personNameError(String value) {
  final name = normalizePersonName(value);
  if (name.isEmpty) {
    return PersonNameError.required;
  }

  if (name.length < personNameMinLength) {
    return PersonNameError.tooShort;
  }

  if (name.length > personNameMaxLength) {
    return PersonNameError.tooLong;
  }

  return _pattern.hasMatch(name) ? null : PersonNameError.invalidFormat;
}

/// Ad hatasının Türkçe metni (salon paneli kayıt ekranıyla aynı).
String personNameMessage(PersonNameError error) => switch (error) {
  PersonNameError.required ||
  PersonNameError.tooShort => 'Adınızı ve soyadınızı yazın.',
  PersonNameError.tooLong =>
    'Adınız soyadınız en fazla $personNameMaxLength karakter olabilir.',
  PersonNameError.invalidFormat =>
    'Adınızı ve soyadınızı yalnız harfle yazın; kesme işareti ve tire '
        'kullanabilirsiniz.',
};

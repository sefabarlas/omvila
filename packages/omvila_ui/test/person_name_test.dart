import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_ui/omvila_ui.dart';

// Kural: T-130 — ad soyad kuralları packages/ui-web/src/format/name.ts ve
// format.test.ts ile aynı örnekler.
void main() {
  group('personNameError', () {
    for (final input in ['', '   ', '\t \n']) {
      test('boş veya yalnız boşluk: zorunlu (${input.codeUnits})', () {
        expect(personNameError(input), PersonNameError.required);
      });
    }

    test('tek harf kısa', () {
      expect(personNameError(' A '), PersonNameError.tooShort);
    });

    test('120 karakter geçerli, 121 uzun', () {
      expect(personNameError('a' * 120), isNull);
      expect(personNameError('a' * 121), PersonNameError.tooLong);
    });

    test('uzunluk boşluklar teke indikten sonra ölçülür', () {
      expect(personNameError('  ${'a' * 60}    ${'b' * 59}  '), isNull);
    });

    for (final input in [
      'Alya Kaya 2',
      '4lya Kaya',
      'Alya_Kaya',
      'Alya Kaya.',
      'Alya, Kaya',
      'Alya@Kaya',
      '-Alya Kaya',
      "'Alya Kaya",
    ]) {
      test('rakam ve başka işaret geçersiz: $input', () {
        expect(personNameError(input), PersonNameError.invalidFormat);
      });
    }

    for (final input in [
      'Alya Kaya',
      'Çağrı Öztürk Şahin',
      'İpek Işık Güneş Ünal',
      'Hâle Kâmil',
      'Ayşe-Nur Yıldız',
      "Dilek O'Brien",
      'Dilek O’Brien',
      'Su',
    ]) {
      test('Türkçe harf, kesme işareti ve tire geçerli: $input', () {
        expect(personNameError(input), isNull);
      });
    }

    test('kodlar sunucuyla aynı', () {
      expect(PersonNameError.fromCode('too_short'), PersonNameError.tooShort);
      expect(PersonNameError.fromCode('x'), isNull);
      expect(
        personNameMessage(PersonNameError.tooLong),
        'Adınız soyadınız en fazla 120 karakter olabilir.',
      );
    });
  });

  group('normalizePersonName', () {
    for (final (input, expected) in [
      ('  Alya   Kaya  ', 'Alya Kaya'),
      ('Alya\t\tKaya', 'Alya Kaya'),
      ('Ayşe  Nur   Yıldız', 'Ayşe Nur Yıldız'),
      ('Çağrı Kaya', 'Çağrı Kaya'),
    ]) {
      test('$input → $expected', () {
        expect(normalizePersonName(input), expected);
      });
    }
  });
}

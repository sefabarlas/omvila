import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_ui/turkish_suffix.dart';

// Özel ada iyelik (tamlayan) eki: ünlü uyumu son ünlüden, ünlüyle biten
// adda kaynaştırma "n" (docs/standartlar/bildirimler.md § ek uyumu).
void main() {
  group('withGenitive', () {
    for (final (name, expected) in [
      ('Kuaför Defne', "Kuaför Defne'nin"),
      ('Spa Moda', "Spa Moda'nın"),
      ('Salon Nur', "Salon Nur'un"),
      ('Berber Göktürk', "Berber Göktürk'ün"),
      ('Güzellik Merkezi', "Güzellik Merkezi'nin"),
      ('Studio Ilgaz', "Studio Ilgaz'ın"),
      ('Salon Duru', "Salon Duru'nun"),
      ('Kuaför Gönül', "Kuaför Gönül'ün"),
      ('  Spa Moda  ', "Spa Moda'nın"),
      ('SALON IŞIK', "SALON IŞIK'ın"),
    ]) {
      test('$name → $expected', () {
        expect(withGenitive(name), expected);
      });
    }

    for (final name in ['Salon 34', 'Studio K', 'Spa Moda.', '', '   ']) {
      test('"$name" → null (ek okunuştan çıkarılamaz)', () {
        expect(withGenitive(name), isNull);
      });
    }
  });

  group('withAblative', () {
    for (final (name, expected) in [
      ('Kadıköy', "Kadıköy'den"),
      ('Moda Sahil', "Moda Sahil'den"),
      ('Merkez', "Merkez'den"),
      ('Beşiktaş', "Beşiktaş'tan"),
      ('Levent', "Levent'ten"),
      ('Moda', "Moda'dan"),
      ('Ataşehir', "Ataşehir'den"),
      ('  Kadıköy ', "Kadıköy'den"),
      ('Koru', "Koru'dan"),
    ]) {
      test('$name → $expected', () {
        expect(withAblative(name), expected);
      });
    }

    // Üç ve daha çok heceli, dar ünlüyle biten son sözcük iyelikli bileşik ad
    // olabilir ("Nişantaşı'ndan"); kısaltma ve sayı da eksiz kurulur.
    for (final name in [
      'Nişantaşı',
      'Bağdat Caddesi',
      'Bostancı',
      'Salon 2',
      'AVM',
      '',
    ]) {
      test('"$name" → null', () {
        expect(withAblative(name), isNull);
      });
    }
  });
}

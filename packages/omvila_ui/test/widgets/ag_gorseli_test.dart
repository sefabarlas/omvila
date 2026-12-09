import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/golden.dart';

// Kural: salon logosu (T-159) ve personel fotoğrafı (T-160) yalnız adres
// varsa çizilir; yüklenirken ve yüklenemezse baş harfler kalır, kırık resim
// görünmez. Kendi görünümü olmadığı için golden yok (çevreleyen kutunun
// goldenleri adres yokken değişmez).
void main() {
  const yedek = Text('KD');

  testWidgets('adres yoksa yalnız baş harfler', (tester) async {
    await tester.pumpWidget(
      omvilaApp(const AgGorseli(url: null, boyut: 44, yedek: yedek)),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.text('KD'), findsOneWidget);
  });

  testWidgets('boş adres de baş harf', (tester) async {
    await tester.pumpWidget(
      omvilaApp(const AgGorseli(url: '', boyut: 44, yedek: yedek)),
    );
    expect(find.byType(Image), findsNothing);
    expect(AgGorseli.varMi(''), isFalse);
    expect(AgGorseli.varMi(null), isFalse);
    expect(AgGorseli.varMi('https://img.test/a.png'), isTrue);
  });

  testWidgets('adres varsa resim; yüklenemezse baş harfler', (tester) async {
    const url = 'https://img.test/brand-logos/x.png';
    await tester.pumpWidget(
      omvilaApp(const AgGorseli(url: url, boyut: 44, yedek: yedek)),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as NetworkImage).url, url);
    expect(image.width, 44);
    expect(find.text('KD'), findsOneWidget);
    // Test ortamında ağ yok: istek hata verir, baş harfler kalır.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('KD'), findsOneWidget);
  });
}

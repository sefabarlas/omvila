import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/golden.dart';

// Kural: mobil README § Boş durumlar — ikon kutusu, başlık, cümle, en çok bir
// eylem; sahte sayı yok.
void main() {
  testWidgets('başlık, açıklama ve tek eylem', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      omvilaApp(
        OmvilaBosDurum(
          ikon: Icons.notifications_none,
          baslik: 'Yeni bildirim yok',
          aciklama: 'Yeni randevu ve iptaller burada görünür.',
          eylemEtiketi: 'Bildirim ayarları',
          onEylem: () => taps++,
        ),
      ),
    );
    expect(find.text('Yeni bildirim yok'), findsOneWidget);
    // Tasarım (O2, isletme Ortak 1): boş durum başlığı 22 pt ExtraBold.
    final title = tester.widget<Text>(find.text('Yeni bildirim yok')).style;
    expect(title?.fontSize, OmvilaYazi.bosDurumBasligi.fontSize);
    expect(title?.fontWeight, FontWeight.w800);
    await tester.tap(find.text('Bildirim ayarları'));
    expect(taps, 1);
  });

  testWidgets('eylem verilmezse buton yok', (tester) async {
    await tester.pumpWidget(
      omvilaApp(
        const OmvilaBosDurum(
          ikon: Icons.event,
          baslik: 'Henüz randevu yok',
          aciklama: 'Randevu aldığınızda burada görünür.',
        ),
      ),
    );
    expect(find.byType(FilledButton), findsNothing);
  });

  // Sonuç yok (MusterilerAramaYok) nötr, taralı zeminde (TakvimKapali)
  // yüzey tonlu ikon kutusu; varsayılan nane.
  testWidgets('ikon kutusu tonu', (tester) async {
    Future<(Color?, Color?)> tonesOf(BosDurumIkonTonu? ton) async {
      await tester.pumpWidget(
        omvilaApp(
          ton == null
              ? const OmvilaBosDurum(
                  ikon: Icons.search,
                  baslik: 'Sonuç yok',
                  aciklama: 'Ad ya da telefonla arayın.',
                )
              : OmvilaBosDurum(
                  ikon: Icons.search,
                  baslik: 'Sonuç yok',
                  aciklama: 'Ad ya da telefonla arayın.',
                  ikonTonu: ton,
                ),
        ),
      );
      final box = tester.widget<Container>(
        find.ancestor(
          of: find.byIcon(Icons.search),
          matching: find.byType(Container),
        ),
      );
      final icon = tester.widget<Icon>(find.byIcon(Icons.search));
      return ((box.decoration! as BoxDecoration).color, icon.color);
    }

    const r = OmvilaRenkler.acik;
    expect(await tonesOf(null), (r.zeminSecili, r.metinMarka));
    expect(await tonesOf(BosDurumIkonTonu.notr), (r.zeminIkincil, r.metin));
    expect(await tonesOf(BosDurumIkonTonu.yuzey), (
      r.zeminYukseltilmis,
      r.metin,
    ));
  });

  omvilaGoldenTest(
    'OmvilaBosDurum nötr',
    fileName: 'bos_durum_notr',
    builder: (_) => const OmvilaBosDurum(
      ikon: Icons.search,
      baslik: '“Kaan Yıl” için sonuç yok',
      aciklama: 'Ad ya da telefonun son 4 hanesiyle arayabilirsiniz.',
      ikonTonu: BosDurumIkonTonu.notr,
    ),
  );

  omvilaGoldenTest(
    'OmvilaBosDurum',
    fileName: 'bos_durum',
    builder: (_) => OmvilaBosDurum(
      ikon: Icons.notifications_none,
      baslik: 'Yeni bildirim yok',
      aciklama:
          'Yeni randevu, onay bekleyen talep, iptal ve sıra hareketleri '
          'burada görünür.',
      eylemEtiketi: 'Bildirim ayarları',
      eylemIkonu: Icons.settings_outlined,
      onEylem: () {},
    ),
  );
}

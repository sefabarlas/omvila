import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/golden.dart';

// Kural: components/AppointmentTicket — onay bekleyen randevuda eylem yerine
// "İşletme onaylayınca SMS ile bildireceğiz"; durum rozeti; tarih/saat/süre.
void main() {
  RandevuKarti kart({List<Widget> eylemler = const [], String? not}) =>
      RandevuKarti(
        salonAdi: 'Nail Studio Moda',
        hizmetVePersonel: 'Manikür · Gizem',
        durum: RandevuDurumu.onayBekliyor,
        tarih: formatDate('2026-12-03', DateStyle.compact),
        saat: '11:00',
        sure: formatDuration(40),
        tutar: '${formatMoney(35000)} yerinde',
        not: not,
        eylemler: eylemler,
      );

  testWidgets('bilgiler ve baş harfler', (tester) async {
    await tester.pumpWidget(
      omvilaApp(kart(not: 'İşletme onaylayınca SMS ile bildireceğiz')),
    );
    expect(find.text('NS'), findsOneWidget);
    expect(find.text('Onay bekliyor'), findsOneWidget);
    expect(find.text('Per 3 Ara'), findsOneWidget);
    expect(find.text('40 dk'), findsOneWidget);
    expect(find.text('350\u00a0₺ yerinde'), findsOneWidget);
    expect(
      find.text('İşletme onaylayınca SMS ile bildireceğiz'),
      findsOneWidget,
    );
  });

  testWidgets('logo adresi varsa logo, yoksa baş harfler (T-159)', (
    tester,
  ) async {
    const url = 'https://img.test/brand-logos/x.png';
    await tester.pumpWidget(
      omvilaApp(
        RandevuKarti(
          salonAdi: 'Nail Studio Moda',
          logoUrl: url,
          hizmetVePersonel: 'Manikür · Gizem',
          tarih: formatDate('2026-12-03', DateStyle.compact),
          saat: '11:00',
          sure: formatDuration(40),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as NetworkImage).url, url);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('NS'), findsOneWidget);

    await tester.pumpWidget(omvilaApp(kart()));
    expect(find.byType(Image), findsNothing);
  });

  // Test yazı tipi her harfi 1 em genişlikte çizer (gerçekten geniş); yatayda
  // taşma olmamalı, satırlar kırılır. Dikeyde ekran kaydırılır.
  testWidgets('1.3× yazıda yatay taşma yok', (tester) async {
    await tester.pumpWidget(
      omvilaApp(
        SingleChildScrollView(
          child: SizedBox(
            width: 358,
            child: kart(not: 'İşletme onaylayınca SMS ile bildireceğiz'),
          ),
        ),
        textScale: 1.3,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  // Kural: AppointmentTicket (YRBasari.png) — tutar ile eylemler tek satırda;
  // ≥ 1.2× yazıda eylemler alt satıra iner (T-115).
  Widget eylemli() => SizedBox(
    width: 358,
    child: kart(
      eylemler: [
        TextButton(onPressed: () {}, child: const Text('İptal et')),
        TextButton(onPressed: () {}, child: const Text('Takvime ekle')),
      ],
    ),
  );

  testWidgets('1× yazıda tutar ve eylemler aynı satırda', (tester) async {
    await tester.pumpWidget(omvilaApp(Center(child: eylemli())));
    final amount = tester.getCenter(find.text('350\u00a0₺ yerinde')).dy;
    final action = tester.getCenter(find.text('Takvime ekle')).dy;
    expect((amount - action).abs(), lessThan(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('1.3× yazıda eylemler alt satırda, taşma yok', (tester) async {
    await tester.pumpWidget(
      omvilaApp(SingleChildScrollView(child: eylemli()), textScale: 1.3),
    );
    final amount = tester.getBottomLeft(find.text('350\u00a0₺ yerinde')).dy;
    final action = tester.getTopLeft(find.text('İptal et')).dy;
    expect(action, greaterThan(amount));
    expect(tester.takeException(), isNull);
  });

  omvilaGoldenTest(
    'RandevuKarti',
    fileName: 'randevu_karti',
    builder: (_) => Column(
      spacing: OmvilaBosluk.bosluk4,
      children: [
        kart(not: 'İşletme onaylayınca SMS ile bildireceğiz'),
        RandevuKarti(
          salonAdi: 'Kuaför Defne',
          hizmetVePersonel: 'Saç kesimi, Fön · Defne Kaya',
          durum: RandevuDurumu.onaylandi,
          tarih: formatDate('2026-11-26', DateStyle.compact),
          saat: '14:30',
          sure: formatDuration(75),
          tutar: formatMoney(124000),
          eylemler: [
            OmvilaButon(
              etiket: 'İptal et',
              tur: OmvilaButonTuru.ikincil,
              boyut: OmvilaButonBoyutu.sm,
              onPressed: () {},
            ),
            OmvilaButon(
              etiket: 'Takvime ekle',
              tur: OmvilaButonTuru.ikincil,
              boyut: OmvilaButonBoyutu.sm,
              onPressed: () {},
            ),
          ],
        ),
      ],
    ),
  );
}

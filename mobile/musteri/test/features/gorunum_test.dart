import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/features/appointments/presentation/basari_ekrani.dart';
import 'package:omvila_musteri/features/appointments/presentation/randevu_detay_ekrani.dart';
import 'package:omvila_musteri/features/appointments/presentation/randevu_sayfalari.dart';
import 'package:omvila_musteri/features/appointments/presentation/randevularim_ekrani.dart';
import 'package:omvila_musteri/features/auth/presentation/giris_ekrani.dart';
import 'package:omvila_musteri/features/booking/presentation/akis_sayfasi.dart';
import 'package:omvila_musteri/features/notifications/presentation/bildirimler_ekrani.dart';
import 'package:omvila_musteri/shared/widgets/durum_desenleri.dart';
import 'package:omvila_musteri/shared/widgets/ic_sayfa.dart';
import 'package:omvila_musteri/shared/widgets/kapat_dugmesi.dart';
import 'package:omvila_musteri/shared/widgets/omvila_logo.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/booking_fixtures.dart';
import '../helpers/fakes.dart';
import '../helpers/harness.dart';

// Kural: docs/tasarim-esitleme/musteri-uygulamasi.md "hata" ve "karar:
// tasarıma dön" satırları; renkler yalnız semantik tokenlardan.
void main() {
  const acik = OmvilaRenkler.acik;
  const koyu = OmvilaRenkler.koyu;

  Color? materialColor(WidgetTester tester, Finder of) => tester
      .widget<Material>(
        find.ancestor(of: of, matching: find.byType(Material)).first,
      )
      .color;

  testWidgets('O3: kapat düğmesi yuvarlak köşeli kare, zemin-ikincil', (
    tester,
  ) async {
    var closed = false;
    await tester.pumpWidget(
      screenApp(
        Scaffold(body: KapatDugmesi(onPressed: () => closed = true)),
        TestDeps(),
      ),
    );
    final material = tester.widget<Material>(
      find
          .ancestor(of: find.byType(InkWell), matching: find.byType(Material))
          .first,
    );
    expect(material.color, acik.zeminIkincil);
    expect(material.borderRadius, BorderRadius.circular(OmvilaKose.koseMd));
    expect(
      tester.getSize(find.byType(InkWell)),
      const Size.square(OmvilaBoyut.dokunmaMin),
    );
    await tester.tap(find.byTooltip('Kapat'));
    expect(closed, isTrue);
  });

  testWidgets('Main #1: zil açık temada zemin-ikincil, koyuda yükseltilmiş', (
    tester,
  ) async {
    for (final (theme, color) in [
      (OmvilaTema.acik(), acik.zeminIkincil),
      (OmvilaTema.koyu(), koyu.zeminYukseltilmis),
    ]) {
      await tester.pumpWidget(
        screenApp(
          const Scaffold(body: Center(child: BildirimZili())),
          TestDeps(store: signedInStore()),
          theme: theme,
        ),
      );
      await settle(tester);
      final bell = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(BildirimZili),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(bell.color, color);
    }
  });

  testWidgets('Main #2: "Yol tarifi" açık temada beyaz yüzey', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      screenApp(
        const Scaffold(body: RandevularimEkrani()),
        TestDeps(store: signedInStore()),
      ),
    );
    await settle(tester);
    expect(
      materialColor(tester, find.text('Yol tarifi')),
      acik.zeminYukseltilmis,
    );
  });

  testWidgets('Giris #2: kelime markası açık temada koyu petrol', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(screenApp(const GirisEkrani(), TestDeps()));
    await settle(tester);
    expect(
      tester.widget<OmvilaLogo>(find.byType(OmvilaLogo)).renk,
      acik.blokMarka,
    );
  });

  testWidgets('RandevuDetay #1: "Onaylandı" nane dolgulu, noktasız hap', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(
      screenApp(
        const RandevuDetayEkrani(id: 'a1'),
        TestDeps(appointments: FakeAppointmentsRepository(detail: detay())),
      ),
    );
    await settle(tester);
    expect(find.byType(OmvilaDurumRozeti), findsNothing);
    final label = tester.widget<Text>(find.text('Onaylandı'));
    expect(label.style?.color, acik.blokMarkaHapMetin);
    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('Onaylandı'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).color, acik.blokMarkaHap);
  });

  testWidgets('Profil #3 ve BeklemeTeklif #3: grup kartı ayırıcıları', (
    tester,
  ) async {
    Widget kart(GrupAyirici ayirici) => GrupKarti(
      ayirici: ayirici,
      children: const [Text('a'), Text('b')],
    );
    await tester.pumpWidget(
      screenApp(Scaffold(body: kart(GrupAyirici.yok)), TestDeps()),
    );
    expect(find.byType(Divider), findsNothing);
    await tester.pumpWidget(
      screenApp(Scaffold(body: kart(GrupAyirici.icten)), TestDeps()),
    );
    final divider = tester.widget<Divider>(find.byType(Divider));
    expect(divider.indent, OmvilaBosluk.bosluk4);
    expect(divider.endIndent, OmvilaBosluk.bosluk4);
  });

  testWidgets('Iptal #2: kapora uyarısı ikonsuz, uyarı renginde, kalın', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(
      screenApp(
        Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: IptalSayfasi(
              randevu: detay(
                deposit: kapora(DepositStatus.received, instructions: false),
              ),
            ),
          ),
        ),
        TestDeps(),
      ),
    );
    await settle(tester);
    final box = find.ancestor(
      of: find.textContaining('kaporanın iadesi'),
      matching: find.byType(BilgiKutusu),
    );
    expect(find.descendant(of: box, matching: find.byType(Icon)), findsNothing);
    final text = tester.widget<Text>(find.textContaining('kaporanın iadesi'));
    expect(text.style?.color, acik.uyari);
    expect(text.style?.fontWeight, FontWeight.w600);
  });

  testWidgets('RandevuErtele #2: süre kalın, metin ayardan', (tester) async {
    await tester.pumpWidget(
      screenApp(
        const Scaffold(
          body: BilgiKutusu(
            metin: 'Saat değişikliği randevudan 6 saat öncesine kadar.',
            kalinParca: '6 saat',
          ),
        ),
        TestDeps(),
      ),
    );
    final text = tester.widget<Text>(
      find.descendant(
        of: find.byType(BilgiKutusu),
        matching: find.byType(Text),
      ),
    );
    final span = text.textSpan! as TextSpan;
    final bold = span.children![1] as TextSpan;
    expect(bold.text, '6 saat');
    expect(bold.style?.fontWeight, FontWeight.w700);
  });

  testWidgets('Durumlar #4: "Salonu ara" nötr dolgulu', (tester) async {
    await tester.pumpWidget(
      screenApp(
        Scaffold(
          body: OnlineRandevuKapaliKutusu(salonAdi: 'Spa Moda', onAra: () {}),
        ),
        TestDeps(),
      ),
    );
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Salonu ara'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(button.style?.backgroundColor?.resolve({}), acik.zeminIkincil);
  });

  // 1.05×: tek satırın payı var; yazı tipi ölçüsü işletim sistemine göre
  // birkaç piksel değişse de (CI Linux) eylemler tutarın yanına sığar.
  for (final scale in [1.0, 1.05, 1.3]) {
    testWidgets('YRBasari #2: tutar ve eylemler, $scale× yazı', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(
        screenApp(
          const BasariEkrani(id: 'a1'),
          TestDeps(appointments: FakeAppointmentsRepository(detail: detay())),
          textScale: scale,
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      final amount = tester.getRect(find.textContaining('salonda'));
      final action = tester.getRect(find.text('Takvime ekle'));
      if (scale < 1.2) {
        expect((amount.center.dy - action.center.dy).abs(), lessThan(4));
      } else {
        expect(action.top, greaterThan(amount.bottom));
      }
    });
  }
}

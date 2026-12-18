import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/customers/presentation/customer_card_screen.dart'
    show appointmentStaffLabel;
import 'package:omvila_isletme/features/customers/presentation/customer_packages_tab.dart';
import 'package:omvila_isletme/shared/widgets.dart' show inlineDay;
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/cash_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/review_fixtures.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-05 KK10/KK11, mobile/isletme/AGENTS.md — Musteriler,
// MusterilerAramaYok, MusterilerBos: arama (ad, telefon, son 4 hane),
// sözleşmedeki süzgeçler, rozetler sunucu etiketlerinden, "Filtreyi
// temizle", "Yeni müşteri olarak ekle" (Idempotency-Key, kayıtlı numarada
// "Mevcut kartı aç"); MusteriKarti/MusteriKartiYeni: sayaçlar, paket, not
// (sağlık bilgisi uyarısı), geçmiş, "Randevu ver" ön dolu; Ara/SMS numara
// yanıtta yoksa manageRevealCustomerPhone; personel rolünde telefon maskeli;
// oturumdaki personelin randevusu "sizinle" (MusteriKartiYeni, staffIds).
void main() {
  const listPath = '/api/v1/manage/customers';
  const selinPath = '/api/v1/manage/customers/$selinId';

  void card(FakeApi api, {bool staff = false}) => api
    ..reply('GET', selinPath, selinJson(staff: staff))
    ..reply('GET', '$selinPath/appointments', customerAppointmentsJson())
    ..reply('GET', '$selinPath/packages', fonPackagePageJson());

  Future<Harness> openList(
    WidgetTester tester, {
    Map<String, Object?>? session,
    FutureOr<FakeResponse> Function(RecordedRequest)? list,
    bool settle = true,
  }) => openTab(
    tester,
    'Müşteriler',
    session: session,
    settle: settle,
    setup: (api) {
      api.on(
        'GET',
        listPath,
        list ??
            (_) => FakeResponse(
              200,
              customerListJson(staff: session == staffSessionJson),
            ),
      );
      card(api, staff: session == staffSessionJson);
    },
  );

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  testWidgets('yükleniyor', (tester) async {
    final pending = Completer<FakeResponse>();
    await openList(tester, list: (_) => pending.future, settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(FakeResponse(200, customerListJson()));
    await tester.pumpAndSettle();
    expect(find.text('Selin Öztürk'), findsOneWidget);
  });

  testWidgets('hata: mesaj ve Tekrar dene', (tester) async {
    var fail = true;
    await openList(
      tester,
      list: (_) => fail
          ? const FakeResponse(500, {'code': 'try_again'})
          : FakeResponse(200, customerListJson()),
    );
    expect(find.text('Müşteriler yüklenemedi'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Selin Öztürk'), findsOneWidget);
  });

  testWidgets('boş: MusterilerBos, arama yok, Müşteri ekle', (tester) async {
    await openList(tester, list: (_) => const FakeResponse(200, emptyPageJson));
    expect(find.text('Henüz müşteriniz yok'), findsOneWidget);
    expect(find.text('Kadıköy'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Müşteri ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni müşteri'), findsOneWidget);
  });

  testWidgets('dolu: satırlar, rozetler, yaklaşan ve son ziyaret', (
    tester,
  ) async {
    await openList(tester);
    expect(find.text('Selin Öztürk'), findsOneWidget);
    // 07:30Z → 10:30 (Europe/Istanbul).
    expect(find.text('Bugün 10:30 · 12 ziyaret'), findsOneWidget);
    expect(find.text('Düzenli'), findsWidgets);
    expect(find.text('2 kez gelmedi'), findsOneWidget);
    expect(find.text('Son ziyaret 12 Kas · 9 ziyaret'), findsOneWidget);
    // Toplam müşteri sayısı sözleşmede yok: sahte sayı gösterilmez.
    expect(find.textContaining('müşteri ·'), findsNothing);
  });

  testWidgets('arama ve süzgeç; sonuç yoksa Filtreyi temizle', (tester) async {
    final h = await openList(
      tester,
      list: (r) => FakeResponse(
        200,
        r.options.queryParameters.containsKey('q')
            ? emptyPageJson
            : customerListJson(),
      ),
    );
    await tester.tap(find.text('Paketli'));
    await tester.pumpAndSettle();
    await search(tester, 'Kaan Yıl');

    final last = h.api.to('GET', listPath).last.options.queryParameters;
    expect(last['q'], 'Kaan Yıl');
    expect(last['filter'], 'WithPackage');
    expect(find.text('“Kaan Yıl” için sonuç yok'), findsOneWidget);
    expect(find.textContaining('“Paketli” filtresi açık.'), findsOneWidget);
    // MusterilerAramaYok: nötr ikon kutusu; butonlar içeriden, tam genişlik
    // değil.
    expect(
      tester.widget<OmvilaBosDurum>(find.byType(OmvilaBosDurum)).ikonTonu,
      BosDurumIkonTonu.notr,
    );
    final field = tester.getSize(find.byType(TextField)).width;
    final clear = find.widgetWithText(OmvilaButon, 'Filtreyi temizle');
    expect(tester.getSize(clear).width, lessThan(field - 40));

    await tester.tap(find.text('Filtreyi temizle'));
    await tester.pumpAndSettle();
    final cleared = h.api.to('GET', listPath).last.options.queryParameters;
    expect(cleared.containsKey('q'), isFalse);
    expect(cleared.containsKey('filter'), isFalse);
    expect(find.text('Selin Öztürk'), findsOneWidget);
  });

  testWidgets('Daha fazla göster: imleçle sonraki sayfa', (tester) async {
    final h = await openList(
      tester,
      list: (r) => FakeResponse(
        200,
        r.options.queryParameters['cursor'] == 'c2'
            ? customerListPage2Json()
            : customerListJson(nextCursor: 'c2'),
      ),
    );
    await tapCentered(tester, find.text('Daha fazla göster'));
    await tester.pumpAndSettle();
    expect(
      h.api.to('GET', listPath).last.options.queryParameters['cursor'],
      'c2',
    );
    expect(find.text('Nur Ateş'), findsOneWidget);
    expect(find.text('Selin Öztürk'), findsOneWidget);
    expect(find.text('Daha fazla göster'), findsNothing);
  });

  testWidgets('Yeni müşteri olarak ekle: aramadaki ad, anahtar, kart açılır', (
    tester,
  ) async {
    final h = await openList(
      tester,
      list: (r) => FakeResponse(
        200,
        r.options.queryParameters.containsKey('q')
            ? emptyPageJson
            : customerListJson(),
      ),
    );
    h.api.reply('POST', listPath, selinJson(), status: 201);
    await search(tester, 'Selin Öztürk');
    await tester.tap(find.text('Yeni müşteri olarak ekle'));
    await tester.pumpAndSettle();

    expect(find.text('Selin Öztürk'), findsWidgets);
    expect(
      find.text(
        'Notlar yalnızca salon ekibine görünür. Sağlık bilgisi yazmayın.',
      ),
      findsOneWidget,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Telefon'),
      '0532 123 45 21',
    );
    await tester.pump();
    await tapCentered(tester, find.text('Müşteriyi ekle'));
    await tester.pumpAndSettle();

    final post = h.api.to('POST', listPath).single;
    expect(post.header('Idempotency-Key'), isNotEmpty);
    expect(post.body, {
      'fullName': 'Selin Öztürk',
      'phone': '+905321234521',
      'birthYear': null,
      'notes': null,
      'sendAppointmentSms': true,
    });
    expect(find.text('ZİYARET'), findsOneWidget);
  });

  testWidgets('Müşteri ekle: kayıtlı numarada Mevcut kartı aç', (tester) async {
    final h = await openList(tester);
    h.api.reply('POST', listPath, {
      'code': 'phone_already_exists',
      'meta': {'brandCustomerId': selinId},
    }, status: 409);
    await tester.tap(find.byTooltip('Müşteri ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Ad soyad'), 'Selin');
    await tester.enterText(
      find.widgetWithText(TextField, 'Telefon'),
      '05321234521',
    );
    await tester.pump();
    await tapCentered(tester, find.text('Müşteriyi ekle'));
    await tester.pumpAndSettle();
    expect(find.text(errorMessage('phone_already_exists')), findsOneWidget);
    await tapCentered(tester, find.text('Mevcut kartı aç'));
    await tester.pumpAndSettle();
    expect(find.text('ZİYARET'), findsOneWidget);
  });

  testWidgets('kart: sayaçlar, sekmeler, randevular, not ve Ara', (
    tester,
  ) async {
    final h = await openList(tester);
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();

    expect(find.text('ZİYARET'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text(formatMoney(1486000)), findsOneWidget);
    expect(find.text('Ürün tercihi var'), findsOneWidget);
    // Kart başlığında sahipte de tam numara yazılmaz, yalnız maskeli.
    expect(find.text('0532 *** ** 21'), findsOneWidget);
    expect(find.text('0532 123 45 21'), findsNothing);
    for (final tab in [
      'Randevular',
      'Paketler',
      'Ödemeler',
      'Değerlendirmeler',
    ]) {
      expect(find.widgetWithText(Tab, tab), findsOneWidget);
    }

    // Randevular sekmesi: bütün satırlar, altta not (MusteriKarti).
    await tester.scrollUntilVisible(
      find.text('Saç kesimi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Hizmet adları her yerde "ve" ile (RandevuDetay ile aynı yardımcı).
    expect(find.text('Boya ve Fön'), findsOneWidget);
    expect(find.text('Bugün · Defne · ${formatMoney(144000)}'), findsOneWidget);
    expect(find.text('Tümü'), findsNothing);
    await tester.scrollUntilVisible(
      find.textContaining('Amonyaksız'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Sağlık bilgisi yazmayın'), findsOneWidget);
    // Not düzenleme ve KVKK izinleri için uç yok (T-111).
    expect(find.text('Düzenle'), findsNothing);
    expect(find.text('İzinler (KVKK)'), findsNothing);

    await tester.scrollUntilVisible(
      find.byTooltip('Ara'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Ara'));
    await tester.pumpAndSettle();
    // Numara yanıtta var (customer.phone.view): açma ucu çağrılmaz.
    expect(h.api.to('POST', '$selinPath/reveal-phone'), isEmpty);
    expect(h.launcher.opened.single, Uri(scheme: 'tel', path: '+905321234521'));

    // Paketler sekmesi: etkin paket.
    await tester.tap(find.widgetWithText(Tab, 'Paketler'));
    await tester.pumpAndSettle();
    expect(find.text('Fön paketi'), findsOneWidget);
    expect(find.text('Etkin'), findsOneWidget);
    expect(find.text('2/5', findRichText: true), findsNothing);
    expect(find.textContaining('2/5', findRichText: true), findsOneWidget);
    expect(find.text('Son gün 31 Aralık · Kadıköy'), findsOneWidget);
    // Devredilemez, yanmış seans yok: eylem yok.
    expect(find.text('Devret'), findsNothing);
    expect(find.text('Seans geri ver'), findsNothing);
    expect(find.text('Paket sat'), findsOneWidget);
  });

  group('Paketler sekmesi', () {
    Future<Harness> openPackages(WidgetTester tester) async {
      final h = await openList(tester);
      h.api.reply('GET', '$selinPath/packages', customerPackagesTabJson());
      await tester.tap(find.text('Selin Öztürk'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(Tab, 'Paketler'));
      await tester.pumpAndSettle();
      return h;
    }

    const pkgPath =
        '/api/v1/manage/customer-packages/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8a01';

    testWidgets('devredilmiş paket kısa satırda', (tester) async {
      await openPackages(tester);
      expect(find.text('Cilt bakımı'), findsOneWidget);
      expect(find.text('Devredildi'), findsOneWidget);
      expect(
        find.text('0/4 seans · 11 Ara · ${formatMoney(216000)}'),
        findsOneWidget,
      );
    });

    testWidgets('Seans geri ver: If-Match ile geri verir', (tester) async {
      final h = await openPackages(tester);
      h.api.reply(
        'POST',
        '$pkgPath/session-usages/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8d01/restore',
        (customerPackagesTabJson()['items']! as List).first
            as Map<String, Object?>,
      );
      await tapCentered(tester, find.text('Seans geri ver'));
      await tester.pumpAndSettle();
      expect(find.text('18 Kasım 14:00'), findsOneWidget);
      expect(find.text('Fön · Defne Yıldız'), findsOneWidget);
      expect(find.text('3/5 seans'), findsOneWidget);
      await tester.tap(find.text('Seansı geri ver'));
      await tester.pumpAndSettle();
      final post = h.api
          .to(
            'POST',
            '$pkgPath/session-usages/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8d01/restore',
          )
          .single;
      expect(post.header('If-Match'), 'v1');
      expect(find.text('Seans pakete geri döndü.'), findsOneWidget);
    });

    testWidgets('Paketi devret: müşteri seçilir, gövde gider', (tester) async {
      final h = await openPackages(tester);
      h.api
        ..reply('GET', listPath, customerListJson())
        ..reply(
          'POST',
          '$pkgPath/transfer',
          (customerPackagesTabJson()['items']! as List).first
              as Map<String, Object?>,
        );
      await tapCentered(tester, find.text('Devret'));
      await tester.pumpAndSettle();
      expect(find.text('Fön · 2 seans'), findsOneWidget);
      expect(find.text('31 Aralık'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(TransferPackageSheet),
          matching: find.byType(TextField),
        ),
        'De',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      final other = find.descendant(
        of: find.byType(TransferPackageSheet),
        matching: find.byType(ListTile),
      );
      final name = (tester.widget<ListTile>(other.last).title! as Text).data!;
      await tester.tap(other.last);
      await tester.pumpAndSettle();
      expect(find.textContaining("Kalan seanslar $name'in"), findsOneWidget);
      await tester.tap(find.text('Paketi devret').last);
      await tester.pumpAndSettle();
      final post = h.api.to('POST', '$pkgPath/transfer').single;
      expect(post.header('If-Match'), 'v1');
      expect(post.header('Idempotency-Key'), isNotNull);
      expect(
        (post.body! as Map)['toBrandCustomerId'],
        isNot('0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b11'),
      );
    });
  });

  testWidgets('kart: Ödemeler ve Değerlendirmeler sekmeleri', (tester) async {
    final h = await openList(tester);
    h.api
      ..reply('GET', '$selinPath/payments', customerPaymentsJson())
      ..reply('GET', '$selinPath/reviews', customerReviewsJson());
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(Tab, 'Ödemeler'));
    await tester.pumpAndSettle();
    expect(find.text('Boya ve fön · kalan'), findsOneWidget);
    expect(find.text('Kapora · 10:30 randevusu'), findsOneWidget);
    expect(find.text('Fön paketi · 5 seans'), findsOneWidget);
    expect(find.text('Bugün 11:40'), findsOneWidget);
    expect(find.text('Havale'), findsOneWidget);
    expect(find.textContaining('OMVILA ödeme almaz'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(Tab, 'Değerlendirmeler'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(Tab, 'Değerlendirmeler'));
    await tester.pumpAndSettle();
    expect(find.text('Boya ve Fön · Defne'), findsOneWidget);
    expect(find.text('21 Ekim'), findsOneWidget);
    expect(find.text('Rengi tam istediğim gibi oldu.'), findsOneWidget);
    expect(find.textContaining('Yanıtınız'), findsOneWidget);
  });

  testWidgets('kart: personelde Ödemeler ve Değerlendirmeler yok', (
    tester,
  ) async {
    await openList(tester, session: staffSessionJson);
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Tab, 'Randevular'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Ödemeler'), findsNothing);
    expect(find.widgetWithText(Tab, 'Değerlendirmeler'), findsNothing);
  });

  testWidgets('kart: sadakat kartı ve Damgayı düzelt', (tester) async {
    final h = await openList(tester);
    h.api.reply('GET', '$selinPath/loyalty-card', loyaltyCardJson());
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();
    expect(find.text('Sadakat kartı'), findsOneWidget);
    expect(find.text('1 hediye hakkı · Fön'), findsOneWidget);
    expect(find.text("Tamamla ve ödeme al'da kullanılır"), findsOneWidget);

    h.api.reply(
      'POST',
      '$selinPath/loyalty-card/adjustments',
      loyaltyCardJson(withReward: false),
    );
    await tapCentered(tester, find.text('Damgayı düzelt'));
    await tester.pumpAndSettle();
    expect(find.text('Düzeltmeden sonra'), findsOneWidget);
    expect(find.text('1/10 damga'), findsOneWidget);
    await tester.tap(find.byTooltip('Artır'));
    await tester.pump();
    expect(find.text('2/10 damga'), findsOneWidget);
    // Neden boşken kaydedilemez.
    await tester.tap(find.text('Düzeltmeyi kaydet'));
    await tester.pump();
    expect(h.api.to('POST', '$selinPath/loyalty-card/adjustments'), isEmpty);
    await tester.enterText(find.byType(TextField).last, 'Kâğıt kart');
    await tester.pump();
    await tester.tap(find.text('Düzeltmeyi kaydet'));
    await tester.pumpAndSettle();
    final post = h.api.to('POST', '$selinPath/loyalty-card/adjustments').single;
    expect(post.body, {'direction': 'Add', 'count': 2, 'reason': 'Kâğıt kart'});
    expect(post.header('Idempotency-Key'), isNotNull);
    expect(find.text('Damga düzeltildi.'), findsOneWidget);
  });

  testWidgets('kart: personelde Damgayı düzelt yok', (tester) async {
    final h = await openList(tester, session: staffSessionJson);
    h.api.reply('GET', '$selinPath/loyalty-card', loyaltyCardJson());
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();
    expect(find.text('Sadakat kartı'), findsOneWidget);
    expect(find.text('Damgayı düzelt'), findsNothing);
  });

  testWidgets('kart: Randevu ver müşteri seçili açar', (tester) async {
    final h = await openList(tester);
    h.api
      ..reply('GET', '/api/v1/manage/services', servicesJson())
      ..reply('GET', '/api/v1/manage/staff', staffJson());
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Randevu ver'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni randevu'), findsOneWidget);
    expect(find.text('Selin Öztürk'), findsOneWidget);
    expect(find.text('0532 *** ** 21 · 12 ziyaret'), findsOneWidget);
  });

  testWidgets('kart: hata ve Tekrar dene', (tester) async {
    var fail = true;
    final h = await openList(tester);
    h.api.on(
      'GET',
      selinPath,
      (_) => fail
          ? const FakeResponse(500, {'code': 'try_again'})
          : FakeResponse(200, selinJson()),
    );
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();
    expect(find.text('Müşteri kartı yüklenemedi'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('ZİYARET'), findsOneWidget);
  });

  testWidgets('MusteriKartiYeni: ilk ziyaret, geçmiş boş, sayaç yok', (
    tester,
  ) async {
    const denizPath = '/api/v1/manage/customers/$denizId';
    final h = await openList(
      tester,
      list: (_) => FakeResponse(200, {
        'items': [denizJson()],
        'nextCursor': null,
      }),
    );
    h.api
      ..reply('GET', denizPath, denizJson())
      ..reply('GET', '$denizPath/appointments', denizAppointmentsJson())
      ..reply('GET', '$denizPath/packages', emptyPageJson);
    await tester.tap(find.text('Deniz Acar'));
    await tester.pumpAndSettle();

    expect(find.text('Yeni müşteri'), findsOneWidget);
    expect(find.text('0532 *** ** 18'), findsOneWidget);
    // Cümle içinde göreli gün küçük harf (web inlineDayLabel).
    expect(find.text('İlk ziyareti bugün 12:00'), findsOneWidget);
    expect(find.text('Saç kesimi · Can'), findsOneWidget);
    expect(find.text('ZİYARET'), findsNothing);
    expect(
      find.textContaining('Henüz tamamlanan randevusu yok.'),
      findsOneWidget,
    );
    expect(find.textContaining('Sağlık bilgisi yazmayın'), findsOneWidget);
    // Yeni müşteri kartında sıra Geçmiş → Notlar (tasarım MusteriKartiYeni;
    // düzenli müşteri kartında başlık "Not").
    expect(find.text('Not'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Geçmiş')).dy,
      lessThan(tester.getTopLeft(find.text('Notlar')).dy),
    );
    // Yıldız ikonu tonlu kare kutuda.
    final box = find.ancestor(
      of: find.byIcon(LucideIcons.sparkles),
      matching: find.byType(Container),
    );
    expect(tester.getSize(box.first), const Size.square(40));
  });

  testWidgets('MusteriKartiYeni: oturumdaki personelin randevusu "sizinle"', (
    tester,
  ) async {
    const denizPath = '/api/v1/manage/customers/$denizId';
    final h = await openList(
      tester,
      session: staffSessionJson,
      list: (_) => FakeResponse(200, {
        'items': [denizJson()],
        'nextCursor': null,
      }),
    );
    h.api
      ..reply('GET', denizPath, denizJson())
      ..reply('GET', '$denizPath/appointments', denizAppointmentsJson())
      ..reply('GET', '$denizPath/packages', emptyPageJson);
    await tester.tap(find.text('Deniz Acar'));
    await tester.pumpAndSettle();

    expect(find.text('Saç kesimi · sizinle'), findsOneWidget);
    expect(find.text('Saç kesimi · Can'), findsNothing);
  });

  group('appointmentStaffLabel', () {
    CustomerAppointmentRow row(List<String> names, [List<String>? ids]) =>
        CustomerAppointmentRow.fromJson({
          'appointmentId': checkedInId,
          'branchId': branchId,
          'startUtc': '2026-11-25T07:30:00Z',
          'status': 'Confirmed',
          'displayStatus': 'Confirmed',
          'serviceNames': ['Saç kesimi'],
          'staffNames': names,
          'staffIds': ?ids,
          'total': {'amountMinor': 45000, 'currency': 'TRY'},
        });

    test('yalnız oturumdaki personel: sizinle', () {
      expect(
        appointmentStaffLabel(row(['Can Yücel'], [canId]), canId),
        'sizinle',
      );
    });

    test('başka personel: ad', () {
      expect(
        appointmentStaffLabel(row(['Can Yücel'], [canId]), defneId),
        'Can',
      );
    });

    test('birlikte başkası da varsa: sizinle önce, diğerleri adıyla', () {
      expect(
        appointmentStaffLabel(
          row(
            ['Defne Kaya', 'Can Yücel', 'Zeynep Aksoy'],
            [defneId, canId, zeynepId],
          ),
          canId,
        ),
        'sizinle, Defne, Zeynep',
      );
    });

    test('staffIds yoksa (eski sunucu) veya oturumda personel yoksa ad', () {
      expect(appointmentStaffLabel(row(['Can Yücel']), canId), 'Can');
      expect(appointmentStaffLabel(row(['Can Yücel'], [canId]), null), 'Can');
    });
  });

  test('inlineDay: göreli gün küçük, tarih olduğu gibi', () {
    const today = '2026-11-25';
    expect(inlineDay('2026-11-25', today), 'bugün');
    expect(inlineDay('2026-11-24', today), 'dün');
    expect(inlineDay('2026-11-26', today), 'yarın');
    expect(inlineDay('2026-10-21', today), '21 Eki');
    expect(inlineDay('2025-10-21', today), '21.10.2025');
  });

  testWidgets('personel: telefon maskeli, arama çalışır, Ara açma ucuyla', (
    tester,
  ) async {
    final h = await openList(tester, session: staffSessionJson);
    h.api.reply('POST', '$selinPath/reveal-phone', {'phone': '+905321234521'});
    await search(tester, '4521');
    expect(h.api.to('GET', listPath).last.options.queryParameters['q'], '4521');
    await tester.tap(find.text('Selin Öztürk'));
    await tester.pumpAndSettle();

    expect(find.text('0532 *** ** 21'), findsOneWidget);
    expect(find.text('0532 123 45 21'), findsNothing);
    await tester.tap(find.byTooltip('Ara'));
    await tester.pumpAndSettle();
    final reveal = h.api.to('POST', '$selinPath/reveal-phone').single;
    expect(reveal.body, {'purpose': 'Call'});
    expect(h.launcher.opened.single, Uri(scheme: 'tel', path: '+905321234521'));
    // Açılan numara ekrana yazılmaz.
    expect(find.text('0532 123 45 21'), findsNothing);
  });

  group('SMS gönder', () {
    // Kural: T-176 (8): SMS kapalıyken SMS eylemi gösterilmez.
    testWidgets('SMS kapalıyken düğme yok', (tester) async {
      await openList(tester);
      await tester.tap(find.text('Selin Öztürk'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('SMS gönder'), findsNothing);
    });

    testWidgets('şablon seçilir, önizleme ve kontör, gönderilir', (
      tester,
    ) async {
      final h = await openList(tester, session: smsOn(ownerSessionJson));
      h.api
        ..reply('GET', '$selinPath/sms', customerSmsOptionsJson())
        ..reply('POST', '$selinPath/sms', {
          'template': 'AppointmentLink',
          'appointmentId': '0193a1b2-7c4d-7e00-9a11-3f5e2a6b8c01',
        });
      await tester.tap(find.text('Selin Öztürk'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('SMS gönder'));
      await tester.pumpAndSettle();

      expect(find.text('Selin Öztürk için bir şablon seçin.'), findsOneWidget);
      expect(find.text('Yarın 15:00 randevusu'), findsNWidgets(2));
      expect(find.text('Kapora bekleyen randevu yok'), findsOneWidget);
      expect(find.textContaining('Hatırlatma: 26 Kasım'), findsOneWidget);
      expect(find.text('842'), findsOneWidget);

      await tester.tap(find.text('Randevu bağlantısı'));
      await tester.pump();
      expect(
        find.text('Kuaför Defne: randevunuzun ayrıntısı.'),
        findsOneWidget,
      );
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.text("SMS'i gönder"));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', '$selinPath/sms').single;
      expect(post.body, {
        'template': 'AppointmentLink',
        'appointmentId': '0193a1b2-7c4d-7e00-9a11-3f5e2a6b8c01',
      });
      expect(post.header('Idempotency-Key'), isNotNull);
      expect(find.text('SMS gönderildi.'), findsOneWidget);
    });

    testWidgets('kontör yetmiyorsa gönder pasif', (tester) async {
      final h = await openList(tester, session: smsOn(ownerSessionJson));
      h.api.reply('GET', '$selinPath/sms', customerSmsOptionsJson(balance: 0));
      await tester.tap(find.text('Selin Öztürk'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('SMS gönder'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Kontör yetmiyor. Kontör ve abonelik salon panelinden yönetilir.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('kontör alın'), findsNothing);
      await tester.tap(find.text("SMS'i gönder"));
      await tester.pumpAndSettle();
      expect(h.api.to('POST', '$selinPath/sms'), isEmpty);
    });
  });
}

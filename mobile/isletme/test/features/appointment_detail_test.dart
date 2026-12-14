import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/presentation/actions_sheet.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/gift_voucher_fixtures.dart';
import '../helpers/product_fixtures.dart';

// Kural: dilim-05 KK5 (OdemeAl: kapora havale düşümü, yöntem çipleri, ikinci
// ödeme, payment_total_mismatch; kart formu yok), KK10 (personel: telefon
// maskeli, arama manageRevealCustomerPhone ile çalışır; kapora, onay ve
// tamamla eylemleri yok), Dilim 4 (KaporaOnay: If-Match + Idempotency-Key,
// hatırlatma bir kez), roller-yetkiler.md (offerToWaitlist yalnız
// waitlist.manage), mobile/isletme/AGENTS.md § Push (bildirimden ayrıntı).
void main() {
  String path(String id, [String action = '']) =>
      '/api/v1/manage/appointments/$id$action';

  Future<Harness> openDetail(
    WidgetTester tester,
    String id, {
    Map<String, Object?>? session,
    FutureOr<FakeResponse> Function()? detail,
    Map<String, Object?>? json,
    bool settle = true,
  }) async {
    final h = Harness()..signIn(session: session);
    h.api
      ..reply('GET', '/api/v1/manage/today', todayJson())
      ..reply('GET', '/api/v1/manage/customers/$customerId/packages', {
        'items': <Object>[],
        'nextCursor': null,
      })
      ..on(
        'GET',
        path(id),
        (_) => detail == null ? FakeResponse(200, json) : detail(),
      );
    await h.pumpApp(tester);
    h.push.simulateOpen(AppointmentTarget(id));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    return h;
  }

  testWidgets('yükleniyor', (tester) async {
    final pending = Completer<FakeResponse>();
    await openDetail(
      tester,
      checkedInId,
      detail: () => pending.future,
      settle: false,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(FakeResponse(200, checkedInJson()));
    await tester.pumpAndSettle();
    expect(find.text('Selin Öztürk'), findsOneWidget);
  });

  testWidgets('hata: mesaj ve Tekrar dene', (tester) async {
    var fail = true;
    await openDetail(
      tester,
      checkedInId,
      detail: () => fail
          ? const FakeResponse(404, {'code': 'not_found'})
          : FakeResponse(200, checkedInJson()),
    );
    expect(find.text('Randevu yüklenemedi'), findsOneWidget);
    expect(find.text(errorMessage('not_found')), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Selin Öztürk'), findsOneWidget);
  });

  testWidgets('dolu: rozet, hizmetler, toplam/kapora/kalan, not', (
    tester,
  ) async {
    await openDetail(tester, checkedInId, json: checkedInJson());
    expect(find.text('ÇAR 25 KASIM · ONLİNE'), findsOneWidget);
    expect(find.text('Geldi · 10:34'), findsOneWidget);
    expect(find.text('10:30–12:00'), findsOneWidget);
    expect(find.text('Boya ve Fön · Defne · 1 sa 30 dk'), findsOneWidget);
    expect(find.text('12. ziyaret · son 21 Ekim'), findsOneWidget);
    expect(find.text('10:30–11:45 · Defne'), findsOneWidget);
    expect(find.text(formatMoney(125000)), findsOneWidget);
    expect(find.text(formatMoney(144000)), findsOneWidget);
    expect(find.text('200\u00a0₺ · havale ile alındı'), findsOneWidget);
    expect(find.text(formatMoney(124000)), findsOneWidget);
    expect(
      find.text('Geçen sefer 7.1 kullanıldı, aynısı isteniyor.'),
      findsOneWidget,
    );
    expect(find.text('Tamamla ve ödeme al'), findsOneWidget);
    expect(find.byTooltip('Diğer işlemler'), findsOneWidget);
  });

  testWidgets('Ara: numara yanıttaysa doğrudan tel: açılır', (tester) async {
    final h = await openDetail(
      tester,
      checkedInId,
      json: checkedInJson(phone: '+905321234521'),
    );
    await tester.tap(find.byTooltip('Ara'));
    await tester.pumpAndSettle();
    expect(h.launcher.opened, [Uri.parse('tel:+905321234521')]);
    expect(
      h.api.to('POST', '/api/v1/manage/customers/$customerId/reveal-phone'),
      isEmpty,
    );
  });

  testWidgets(
    'personel: telefon maskeli, Ara/SMS numarayı açar, yönetim eylemleri yok',
    (tester) async {
      final h = await openDetail(
        tester,
        checkedInId,
        session: smsOn(staffSessionJson),
        json: checkedInJson(),
      );
      h.api.on(
        'POST',
        '/api/v1/manage/customers/$customerId/reveal-phone',
        (_) => const FakeResponse(200, {'phone': '+905321234521'}),
      );
      expect(find.textContaining('1234521'), findsNothing);
      expect(find.text('0532 123 45 21'), findsNothing);
      expect(find.text('Tamamla ve ödeme al'), findsNothing);

      await tester.tap(find.byTooltip('Ara'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('SMS'));
      await tester.pumpAndSettle();

      final reveals = h.api.to(
        'POST',
        '/api/v1/manage/customers/$customerId/reveal-phone',
      );
      expect(
        [for (final r in reveals) r.body],
        [
          {'purpose': 'Call'},
          {'purpose': 'Sms'},
        ],
      );
      expect(h.launcher.opened, [
        Uri.parse('tel:+905321234521'),
        Uri.parse('sms:+905321234521'),
      ]);
      // Numara ekrana yazılmaz.
      expect(find.textContaining('1234521'), findsNothing);
    },
  );

  // Kural: T-176 (8): SMS kapalıyken SMS eylemi gösterilmez.
  testWidgets('SMS kapalı: Ara var, SMS yok', (tester) async {
    await openDetail(tester, checkedInId, json: checkedInJson());
    expect(find.byTooltip('Ara'), findsOneWidget);
    expect(find.byTooltip('SMS'), findsNothing);
  });

  testWidgets('personel: kapora bekleyen randevuda kapora eylemi yok', (
    tester,
  ) async {
    await openDetail(
      tester,
      depositId,
      session: staffSessionJson,
      json: depositJson(),
    );
    expect(find.text('150\u00a0₺ · havale bildirildi'), findsOneWidget);
    expect(find.text('Kaporayı kontrol et'), findsNothing);
    expect(find.text('Onayla'), findsNothing);
  });

  testWidgets('Geldi: If-Match ile check-in', (tester) async {
    final h = await openDetail(tester, confirmedId, json: confirmedJson());
    h.api.reply('POST', path(confirmedId, '/check-in'), confirmedJson());
    await tester.tap(find.text('Geldi'));
    await tester.pumpAndSettle();
    final post = h.api.to('POST', path(confirmedId, '/check-in')).single;
    expect(post.header('If-Match'), 'v5');
    expect(find.text('Müşteri geldi olarak işaretlendi.'), findsOneWidget);
  });

  group('OdemeAl', () {
    Future<Harness> openCheckout(
      WidgetTester tester, {
      Map<String, Object?>? packages,
      Map<String, Object?>? loyalty,
    }) async {
      final h = await openDetail(tester, checkedInId, json: checkedInJson());
      if (loyalty != null) {
        h.api.reply(
          'GET',
          '/api/v1/manage/customers/$customerId/loyalty-card',
          loyalty,
        );
      }

      if (packages != null) {
        h.api.reply(
          'GET',
          '/api/v1/manage/customers/$customerId/packages',
          packages,
        );
      }

      await tester.tap(find.text('Tamamla ve ödeme al'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('kalemler, kapora (havale) düşümü, kart formu yok', (
      tester,
    ) async {
      await openCheckout(tester);
      expect(find.text('Boya · Defne'), findsOneWidget);
      expect(find.text('Fön · Defne'), findsOneWidget);
      expect(find.text('Kapora (havale)'), findsOneWidget);
      expect(find.text('Kapora (online)'), findsNothing);
      expect(find.text('−200\u00a0₺'), findsOneWidget);
      expect(find.text('Alınacak'), findsOneWidget);
      for (final m in ['Nakit', 'Kart', 'Havale']) {
        expect(find.text(m), findsOneWidget);
      }

      expect(find.text('Paketten'), findsNothing);
      expect(find.text('1.240\u00a0₺ al ve tamamla'), findsOneWidget);
      // OMVILA ödeme almaz: kart numarası alanı yok.
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('Kart ile tamamla: If-Match + Idempotency-Key', (tester) async {
      final h = await openCheckout(tester);
      h.api.reply('POST', path(checkedInId, '/complete'), checkedInJson());
      await tester.tap(find.text('Kart'));
      await tester.pump();
      await tester.tap(find.text('1.240\u00a0₺ al ve tamamla'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(checkedInId, '/complete')).single;
      expect(post.header('If-Match'), 'v3');
      expect(post.header('Idempotency-Key'), isNotEmpty);
      expect(post.body, {
        'payments': [
          {
            'method': 'Card',
            'amount': {'amountMinor': 124000, 'currency': 'TRY'},
          },
        ],
      });
      expect(
        find.text('Randevu tamamlandı, ödeme kasaya işlendi.'),
        findsOneWidget,
      );
    });

    testWidgets('İkinci ödeme ve payment_total_mismatch', (tester) async {
      final h = await openCheckout(tester);
      h.api.reply('POST', path(checkedInId, '/complete'), {
        'code': 'payment_total_mismatch',
        'meta': {'expectedAmountMinor': 100000},
      }, status: 409);
      await tester.tap(find.text('İkinci ödeme ekle'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.first, '1000');
      await tester.enterText(fields.last, '240');
      await tester.tap(find.text('1.240\u00a0₺ al ve tamamla'));
      await tester.pumpAndSettle();
      final first = h.api.to('POST', path(checkedInId, '/complete')).single;
      expect(first.body, {
        'payments': [
          {
            'method': 'Cash',
            'amount': {'amountMinor': 100000, 'currency': 'TRY'},
          },
          {
            'method': 'Card',
            'amount': {'amountMinor': 24000, 'currency': 'TRY'},
          },
        ],
      });
      expect(
        find.text(
          'Alınacak tutar 1.000\u00a0₺ olmalı. Tutarları kontrol edin.',
        ),
        findsOneWidget,
      );

      // Toplam tutmazsa istek gitmez.
      await tester.enterText(fields.last, '100');
      await tester.tap(find.text('1.240\u00a0₺ al ve tamamla'));
      await tester.pumpAndSettle();
      expect(h.api.to('POST', path(checkedInId, '/complete')), hasLength(1));
      expect(find.textContaining('aynı olmalı'), findsOneWidget);
    });

    testWidgets('Hediye çeki: kodla bulunur, bakiye kutusu, gövde', (
      tester,
    ) async {
      final h = await openCheckout(tester);
      h.api
        ..reply(
          'GET',
          '/api/v1/manage/gift-vouchers/lookup',
          voucherJson(
            id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd002',
            code: 'R8TD-3HWN',
            amountMinor: 150000,
            expiresOn: '2027-11-18',
          ),
        )
        ..reply('POST', path(checkedInId, '/complete'), checkedInJson());
      await tester.tap(find.text('Hediye çeki'));
      await tester.pumpAndSettle();
      expect(find.text('Çekle öde ve tamamla'), findsOneWidget);
      expect(
        find.textContaining('çek satıldığı gün tahsil edildi'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField).first, 'r8td-3hwn');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        h.api
            .to('GET', '/api/v1/manage/gift-vouchers/lookup')
            .single
            .options
            .queryParameters['code'],
        'R8TD3HWN',
      );
      expect(
        find.textContaining("18 Kasım 2027'ye kadar", findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('ödemeden sonra 260', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Çekle öde ve tamamla'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(checkedInId, '/complete')).single;
      expect(post.body, {
        'payments': <Object?>[],
        'giftVoucherRedemptions': [
          {
            'giftVoucherId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd002',
            'amount': {'amountMinor': 124000, 'currency': 'TRY'},
          },
        ],
      });
    });

    testWidgets('Ürün ekle: ürün alınacağa eklenir, productLines gider', (
      tester,
    ) async {
      final h = await openCheckout(tester);
      h.api
        ..reply('GET', '/api/v1/manage/products', productPageJson())
        ..reply('GET', '/api/v1/manage/staff', staffJson())
        ..reply('POST', path(checkedInId, '/complete'), checkedInJson());
      await tester.tap(find.text('Ürün ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'şampuan');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Onarıcı şampuan 250 ml').first);
      await tester.pumpAndSettle();
      expect(find.text('Satan personel · ürün primi'), findsOneWidget);
      final button = find.text('1.660\u00a0₺ al ve tamamla');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      final body =
          h.api.to('POST', path(checkedInId, '/complete')).single.body!
              as Map<String, Object?>;
      expect(body['payments'], [
        {
          'method': 'Cash',
          'amount': {'amountMinor': 166000, 'currency': 'TRY'},
        },
      ]);
      expect(body['productLines'], [
        {'productId': productId(1), 'quantity': 1},
      ]);
      expect(body['productSellerStaffId'], isA<String>());
    });

    testWidgets('Hediye çeki: bakiye yetmezse ikinci ödeme', (tester) async {
      final h = await openCheckout(tester);
      h.api
        ..reply(
          'GET',
          '/api/v1/manage/gift-vouchers/lookup',
          voucherJson(
            id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd003',
            code: 'PN3F-8LKD',
            balanceMinor: 30000,
          ),
        )
        ..reply('POST', path(checkedInId, '/complete'), checkedInJson());
      await tester.tap(find.text('Hediye çeki'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'PN3F8LKD');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Çekle öde ve tamamla'));
      await tester.pumpAndSettle();
      expect(find.textContaining('bakiyesini'), findsOneWidget);
      expect(h.api.to('POST', path(checkedInId, '/complete')), isEmpty);

      await tester.enterText(find.byType(TextField).at(1), '300');
      await tester.tap(find.text('İkinci ödeme ekle'));
      await tester.pumpAndSettle();
      expect(find.text('İkinci ödeme ekle'), findsNothing);
      await tester.ensureVisible(find.text('1.240\u00a0₺ al ve tamamla'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1.240\u00a0₺ al ve tamamla'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(checkedInId, '/complete')).single;
      expect(post.body, {
        'payments': [
          {
            'method': 'Card',
            'amount': {'amountMinor': 94000, 'currency': 'TRY'},
          },
        ],
        'giftVoucherRedemptions': [
          {
            'giftVoucherId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd003',
            'amount': {'amountMinor': 30000, 'currency': 'TRY'},
          },
        ],
      });
    });

    testWidgets('Hediye çeki: bilinmeyen kod', (tester) async {
      final h = await openCheckout(tester);
      h.api.reply('GET', '/api/v1/manage/gift-vouchers/lookup', {
        'code': 'not_found',
      }, status: 404);
      await tester.tap(find.text('Hediye çeki'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'AAAA-BBBB');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Bu kodla çek bulunamadı.'), findsOneWidget);
    });

    testWidgets('Sadakat hediyesi: kalem 0 ₺, gövdede hak', (tester) async {
      final h = await openCheckout(tester, loyalty: loyaltyCardJson());
      h.api.reply('POST', path(checkedInId, '/complete'), checkedInJson());
      expect(find.text('Sadakat hediyesini kullan'), findsOneWidget);
      expect(
        find.text('1 hediye hakkı · Fön kalemine uygulanır'),
        findsOneWidget,
      );
      await tester.tap(find.text('Sadakat hediyesini kullan'));
      await tester.pumpAndSettle();
      expect(find.text('Hediye'), findsOneWidget);
      expect(find.text('1.050\u00a0₺ al ve tamamla'), findsOneWidget);
      await tester.tap(find.text('Kart'));
      await tester.pump();
      await tester.tap(find.text('1.050\u00a0₺ al ve tamamla'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(checkedInId, '/complete')).single;
      expect(post.body, {
        'payments': [
          {
            'method': 'Card',
            'amount': {'amountMinor': 105000, 'currency': 'TRY'},
          },
        ],
        'loyaltyRewardRedemption': {
          'appointmentItemId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5c23',
          'loyaltyRewardId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7a01',
        },
      });
    });

    testWidgets('Sadakat hediyesi: hak yoksa kutu yok', (tester) async {
      await openCheckout(tester, loyalty: loyaltyCardJson(withReward: false));
      expect(find.text('Sadakat hediyesini kullan'), findsNothing);
    });

    testWidgets('Paketten: eşleşen kalem düşülür', (tester) async {
      final h = await openCheckout(tester, packages: fonPackagePageJson());
      h.api.reply('POST', path(checkedInId, '/complete'), checkedInJson());
      // OdemeAl: dört yöntem çipi 1× yazıda tek satırda.
      final rowY = tester.getTopLeft(find.text('Nakit')).dy;
      for (final m in ['Kart', 'Havale', 'Paketten']) {
        expect(tester.getTopLeft(find.text(m)).dy, rowY);
      }

      await tester.tap(find.text('Paketten'));
      await tester.pumpAndSettle();
      expect(find.text('Paketten (Fön paketi)'), findsOneWidget);
      expect(find.text('1.050\u00a0₺ al ve tamamla'), findsOneWidget);
      await tester.tap(find.text('1.050\u00a0₺ al ve tamamla'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(checkedInId, '/complete')).single;
      expect(post.body, {
        'payments': [
          {
            'method': 'Cash',
            'amount': {'amountMinor': 105000, 'currency': 'TRY'},
          },
        ],
        'packageRedemptions': [
          {
            'appointmentItemId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5c23',
            'customerPackageItemId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8c01',
          },
        ],
      });
    });
  });

  group('KaporaOnay', () {
    testWidgets('bilgiler ve Kapora geldi', (tester) async {
      final h = await openDetail(tester, depositId, json: depositJson());
      h.api.reply(
        'POST',
        path(depositId, '/deposit/mark-received'),
        confirmedJson(),
      );
      await tester.tap(find.text('Kaporayı kontrol et'));
      await tester.pumpAndSettle();
      expect(find.text('Gizem Arslan · 14:30'), findsOneWidget);
      expect(find.text('Fön · Mert Demir'), findsOneWidget);
      expect(find.text('150\u00a0₺'), findsOneWidget);
      expect(find.text('OMV-7K2X'), findsOneWidget);
      expect(find.text('“Havaleyi yaptım” · 11:52'), findsOneWidget);
      // KaporaOnay: bildirim saati 1× yazıda tek satırda.
      final reported = find.text('“Havaleyi yaptım” · 11:52');
      expect(
        tester.getSize(reported).height,
        lessThan(tester.widget<Text>(reported).style!.fontSize! * 2),
      );
      // Tutma 10:30Z, şimdi 09:10Z.
      expect(find.text('1 sa 20 dk'), findsOneWidget);

      await tester.tap(find.text('Kapora geldi'));
      await tester.pumpAndSettle();
      final post = h.api
          .to('POST', path(depositId, '/deposit/mark-received'))
          .single;
      expect(post.header('If-Match'), 'W/"8839"');
      expect(post.header('Idempotency-Key'), isNotEmpty);
      expect(find.text('Kapora işaretlendi, randevu onaylandı.'), findsOne);
    });

    // Kural: T-176 (8) (f), T-177: kapora isteği ulaşmadıysa iptal olmaz.
    testWidgets('kapora isteği ulaşmadı: uyarı, süre yok, Müşteriyi ara', (
      tester,
    ) async {
      final h = await openDetail(
        tester,
        depositId,
        json: unreachedDepositJson(),
      );
      h.api.on(
        'POST',
        '/api/v1/manage/customers/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b11'
            '/reveal-phone',
        (_) => const FakeResponse(200, {'phone': '+905321234548'}),
      );
      await tester.tap(find.text('Kaporayı kontrol et'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Müşteriye ulaşılamadı.'), findsOneWidget);
      expect(find.text('Otomatik iptal'), findsOneWidget);
      expect(find.text('Kapalı'), findsOneWidget);
      expect(find.text('Kalan süre'), findsNothing);

      await tester.tap(find.text('Müşteriyi ara'));
      await tester.pumpAndSettle();
      expect(h.launcher.opened, [Uri.parse('tel:+905321234548')]);
    });

    testWidgets('hatırlatma zaten gönderildiyse buton pasif', (tester) async {
      final h = await openDetail(tester, depositId, json: depositJson());
      h.api.reply('POST', path(depositId, '/deposit/remind'), {
        'code': 'deposit_reminder_already_sent',
      }, status: 409);
      await tester.tap(find.text('Kaporayı kontrol et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hatırlat'));
      await tester.pumpAndSettle();
      expect(
        find.text(errorMessage('deposit_reminder_already_sent')),
        findsOneWidget,
      );
      expect(find.text('Hatırlatıldı'), findsOneWidget);
    });

    // Dilim 10 KK5: "Kaporasız onayla" waiveDeposit = true ile onaylar.
    testWidgets('Kaporasız onayla', (tester) async {
      final h = await openDetail(tester, depositId, json: depositJson());
      h.api.reply('POST', path(depositId, '/approve'), confirmedJson());
      await tester.tap(find.text('Kaporayı kontrol et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaporasız onayla'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(depositId, '/approve')).single;
      expect(post.header('If-Match'), 'W/"8839"');
      expect(post.body, {'waiveDeposit': true});
      expect(find.text('Kapora almadan onaylandı.'), findsOneWidget);
    });

    testWidgets('onay izni yoksa Kaporasız onayla yok', (tester) async {
      await openDetail(
        tester,
        depositId,
        session: {
          ...ownerSessionJson,
          'permissions': [
            for (final p in ownerSessionJson['permissions']! as List<Object?>)
              if (p != 'appointment.approve') p,
          ],
        },
        json: depositJson(),
      );
      await tester.tap(find.text('Kaporayı kontrol et'));
      await tester.pumpAndSettle();
      expect(find.text('Hatırlat'), findsOneWidget);
      expect(find.text('Kaporasız onayla'), findsNothing);
    });
  });

  // Dilim 10 KK5: kapora alınmış iptal randevuda "Salon iade etti"
  // (RandevuDetayIade → KaporaIade); kısmi tutar, If-Match + Idempotency-Key.
  group('Salon iade etti', () {
    testWidgets('kısmi iade kaydedilir', (tester) async {
      final h = await openDetail(
        tester,
        depositId,
        json: cancelledDepositJson(),
      );
      h.api.reply(
        'POST',
        path(depositId, '/deposit/refund'),
        cancelledDepositJson(),
      );
      await tester.tap(find.text('Salon iade etti'));
      await tester.pumpAndSettle();
      expect(find.text('Alınan kapora'), findsOneWidget);
      await tester.enterText(_field('İade edilen tutar'), '100');
      await tester.enterText(
        _field('Not (isteğe bağlı)'),
        'Müşteri erteleyemedi',
      );
      await tester.tap(find.text('İadeyi kaydet'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(depositId, '/deposit/refund')).single;
      expect(post.header('If-Match'), 'W/"8839"');
      expect(post.header('Idempotency-Key'), isNotEmpty);
      expect(post.body, {
        'amount': {'amountMinor': 10000, 'currency': 'TRY'},
        'note': 'Müşteri erteleyemedi',
      });
      expect(find.text('İade kaydedildi.'), findsOneWidget);
    });

    testWidgets('alınan kaporadan fazlası gönderilmez', (tester) async {
      final h = await openDetail(
        tester,
        depositId,
        json: cancelledDepositJson(),
      );
      await tester.tap(find.text('Salon iade etti'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('İade edilen tutar'), '200');
      await tester.tap(find.text('İadeyi kaydet'));
      await tester.pumpAndSettle();
      expect(h.api.to('POST', path(depositId, '/deposit/refund')), isEmpty);
      expect(find.text('En çok 150 ₺ iade edilebilir.'), findsOneWidget);
    });

    testWidgets('personel göremez', (tester) async {
      await openDetail(
        tester,
        depositId,
        session: staffSessionJson,
        json: cancelledDepositJson(),
      );
      expect(find.text('Salon iade etti'), findsNothing);
    });
  });

  // RandevuDetayIade: kapora alınmış iptal randevuda Kapora kartı ve Geçmiş.
  group('Kapora kartı ve Geçmiş', () {
    testWidgets('iade işaretlenmedi', (tester) async {
      await openDetail(tester, depositId, json: cancelledDepositJson());
      expect(find.text('Kapora'), findsOneWidget);
      expect(find.text('150 ₺ · havale, 25 Kas'), findsOneWidget);
      expect(find.text('OMV-7K2X'), findsOneWidget);
      expect(find.text('İşaretlenmedi'), findsOneWidget);
      expect(find.textContaining('OMVILA para göndermez'), findsOneWidget);
      expect(find.text('Hizmetler'), findsNothing);
      expect(find.text('Toplam'), findsNothing);
      expect(find.text('Geçmiş'), findsOneWidget);
      expect(
        find.text('Online talep oluşturuldu, kodla doğrulandı'),
        findsOneWidget,
      );
      expect(find.text('24 Kas 11:40'), findsOneWidget);
      expect(find.text('Kapora geldi'), findsOneWidget);
      expect(find.text('25 Kas 09:12'), findsOneWidget);
      expect(find.text('Müşteri randevuyu iptal etti'), findsOneWidget);
    });

    testWidgets('iade edildi', (tester) async {
      await openDetail(tester, depositId, json: refundedDepositJson());
      expect(find.text('100 ₺ · 27 Kas'), findsOneWidget);
      expect(find.text('İşaretlenmedi'), findsNothing);
      expect(find.text('Salon iade etti'), findsNothing);
    });

    testWidgets('kaporasız randevuda yok', (tester) async {
      await openDetail(tester, confirmedId, json: confirmedJson());
      expect(find.text('Geçmiş'), findsNothing);
      expect(find.text('Toplam'), findsOneWidget);
    });
  });

  group('RandevuIslem', () {
    testWidgets('seçenekler; uç olmayanlar gösterilmez', (tester) async {
      await openDetail(tester, confirmedId, json: confirmedJson());
      await tester.tap(find.byTooltip('Diğer işlemler'));
      await tester.pumpAndSettle();
      expect(find.text('Derya Şahin · 13:00'), findsOneWidget);
      expect(find.text('Saati veya personeli değiştir'), findsOneWidget);
      expect(find.text('Randevuyu iptal et'), findsOneWidget);
      expect(find.text('Hizmet ekle'), findsNothing);
      expect(find.text('Müşteriye mesaj gönder'), findsNothing);
    });

    testWidgets('iptal: bekleme listesi anahtarı (sahip)', (tester) async {
      final h = await openDetail(tester, confirmedId, json: confirmedJson());
      h.api.reply('POST', path(confirmedId, '/cancel'), confirmedJson());
      await tester.tap(find.byTooltip('Diğer işlemler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Randevuyu iptal et'));
      await tester.pumpAndSettle();
      expect(find.text('Saati bekleme listesine aç'), findsOneWidget);
      await tester.tap(find.text('Saati bekleme listesine aç'));
      await tester.pump();
      await tester.tap(find.widgetWithText(OmvilaButon, 'Randevuyu iptal et'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', path(confirmedId, '/cancel')).single;
      expect(post.header('If-Match'), 'v5');
      expect(post.body, {
        'reason': 'CustomerRequested',
        'note': null,
        'notifyCustomer': true,
        'offerToWaitlist': false,
      });
      expect(find.text('Randevu iptal edildi.'), findsOneWidget);
    });

    testWidgets('iptal: personelde bekleme listesi anahtarı yok', (
      tester,
    ) async {
      await openDetail(
        tester,
        confirmedId,
        session: staffSessionJson,
        json: confirmedJson(),
      );
      await tester.tap(find.byTooltip('Diğer işlemler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Randevuyu iptal et'));
      await tester.pumpAndSettle();
      expect(find.text('Müşteriye bildir'), findsOneWidget);
      expect(find.text('Saati bekleme listesine aç'), findsNothing);
    });

    // T-109 (5): "Gelmedi işaretini geri al" yalnız NoShow randevuda.
    test('geri al yalnız gelmedi durumunda', () {
      final owner = session(ownerSessionJson);
      final checkedIn = AppointmentDetail.fromJson(checkedInJson());
      expect(
        availableActions(owner, checkedIn),
        isNot(contains(AppointmentAction.undoNoShow)),
      );
      final noShow = AppointmentDetail.fromJson({
        ...checkedInJson(),
        'status': 'NoShow',
        'displayStatus': 'NoShow',
      });
      expect(
        availableActions(owner, noShow),
        contains(AppointmentAction.undoNoShow),
      );
    });

    // T-162: personel (anahtar açık, izin oturumda) yalnız Onaylandı randevuyu
    // iptal eder; onay bekleyen talep appointment.approve ister.
    test('personel onay bekleyen talebi iptal etmez', () {
      final staff = session(staffSessionJson);
      final pending = AppointmentDetail.fromJson({
        ...confirmedJson(),
        'status': 'PendingApproval',
        'displayStatus': 'PendingApproval',
      });
      expect(
        availableActions(staff, pending),
        isNot(contains(AppointmentAction.cancel)),
      );
      expect(
        availableActions(staff, AppointmentDetail.fromJson(confirmedJson())),
        contains(AppointmentAction.cancel),
      );
      expect(
        availableActions(session(ownerSessionJson), pending),
        contains(AppointmentAction.cancel),
      );
    });

    testWidgets('gelmiş randevuyu personel iptal edemez', (tester) async {
      await openDetail(
        tester,
        checkedInId,
        session: staffSessionJson,
        json: checkedInJson(),
      );
      expect(find.byTooltip('Diğer işlemler'), findsNothing);
    });
  });
}

/// Etiketi alanın üstünde olan metin alanı.
Finder _field(String label) => find.descendant(
  of: find.widgetWithText(LabeledField, label),
  matching: find.byType(TextField),
);

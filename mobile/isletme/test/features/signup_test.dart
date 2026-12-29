import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';
import 'package:omvila_isletme/shared/ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';

// Kural: dilim-10 KK1 (telefonla kayıt: ad soyad, işletme adı, tür, telefon,
// kullanım koşulları; SMS kodundan sonra işletme oluşur ve Bugün açılır),
// ürün kuralı 7 (salon girişi yalnız telefon + SMS kodu), T-130 (ad soyad
// zorunlu), T-156 (koşul kabulü ve aydınlatma sürümü).
void main() {
  const otpRequest = '/api/v1/manage/auth/otp/request';
  const otpVerify = '/api/v1/manage/auth/otp/verify';
  const signup = '/api/v1/manage/auth/signup';

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(LabeledField, label),
    matching: find.byType(TextField),
  );

  Harness signedOut() => Harness()
    ..push = FakePushService()
    ..api.reply('POST', otpRequest, otpChallengeJson, status: 202);

  Future<void> openSignup(WidgetTester tester, Harness h) async {
    await h.pumpApp(tester);
    await tester.tapOnText(find.textRange.ofSubstring('İşletmenizi oluşturun'));
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(
    WidgetTester tester, {
    bool phone = true,
    String industry = 'Berber',
  }) async {
    await tester.enterText(field('Adınız soyadınız'), '  Defne   Kaya ');
    await tester.enterText(field('İşletme adı'), 'Kuaför Defne');
    await tester.ensureVisible(find.text(industry));
    await tester.pumpAndSettle();
    await tester.tap(find.text(industry));
    if (phone) {
      await tester.ensureVisible(field('Cep telefonunuz'));
      await tester.enterText(field('Cep telefonunuz'), '532 418 77 05');
    }
  }

  Future<void> acceptTerms(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
  }

  Future<void> tapSubmit(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('kayıt → kod → işletme oluşur → bildirim izni', (tester) async {
    final h = signedOut();
    h.api
      ..reply('POST', otpVerify, {
        'result': 'SignupRequired',
        'signupToken': 'st-1',
      })
      ..reply('POST', signup, signedInJson, status: 201)
      ..reply('GET', '/api/v1/manage/session', ownerSessionJson);
    await openSignup(tester, h);

    expect(find.text('İşletmenizi oluşturun'), findsOneWidget);
    expect(find.text('1 / 2 · Ücretsiz deneme, kart gerekmez'), findsOneWidget);
    await fillForm(tester);
    await acceptTerms(tester);
    await tapSubmit(tester, 'Doğrulama kodu gönder');

    expect(h.api.to('POST', otpRequest).single.body, {
      'phone': '+905324187705',
      'purpose': 'Signup',
    });
    expect(find.text('İşletmeyi oluştur'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).last, '482193');
    await tester.pumpAndSettle();

    final request = h.api.to('POST', signup).single;
    expect(request.header('X-Client-Type'), 'mobile');
    expect(request.body, {
      'signupToken': 'st-1',
      'businessName': 'Kuaför Defne',
      'industryCode': 'barber',
      'ownerFullName': 'Defne Kaya',
      'acceptedTerms': true,
      'privacyNoticeVersion': privacyNoticeVersion,
    });
    expect(h.store.values['auth.refreshToken'], 'rt-1');
    expect(find.text('Talepleri anında görün'), findsOneWidget);
  });

  // Kural: dilim-14 kabul kriteri 1 (altı yeni tür "Diğer"den önce; seçilen tür
  // o kodla kaydolur).
  testWidgets('yeni işletme türüyle kayıt', (tester) async {
    final h = signedOut();
    h.api
      ..reply('POST', otpVerify, {
        'result': 'SignupRequired',
        'signupToken': 'st-1',
      })
      ..reply('POST', signup, signedInJson, status: 201)
      ..reply('GET', '/api/v1/manage/session', ownerSessionJson);
    await openSignup(tester, h);

    expect(
      tester
          .widgetList<SelectChip>(find.byType(SelectChip, skipOffstage: false))
          .map((chip) => chip.label),
      [
        'Kuaför',
        'Berber',
        'Güzellik salonu',
        'Tırnak',
        'Spa ve masaj',
        'Diyetisyen',
        'Dövme ve piercing',
        'Pet kuaförü',
        'Kişisel antrenör',
        'Özel ders',
        'Fotoğraf stüdyosu',
        'Danışmanlık ve koçluk',
        'Diğer',
      ],
    );
    await fillForm(tester, industry: 'Danışmanlık ve koçluk');
    await acceptTerms(tester);
    await tapSubmit(tester, 'Doğrulama kodu gönder');
    await tester.enterText(find.byType(EditableText).last, '482193');
    await tester.pumpAndSettle();

    final body = h.api.to('POST', signup).single.body! as Map<String, dynamic>;
    expect(body['industryCode'], 'consulting');
  });

  // Adresler dart-define'dan (TERMS_OF_USE_URL, PRIVACY_NOTICE_URL); yoksa
  // metin bağlantısız yazılır (T-56 (7) deseni), sabit adres kodda yok.
  testWidgets('koşullar ve aydınlatma metni dış tarayıcıda açılır', (
    tester,
  ) async {
    final terms = Uri.parse('https://omvila.com.tr/yasal/kullanim-kosullari/');
    final notice = Uri.parse('https://omvila.com.tr/yasal/kvkk/');
    final h = signedOut()
      ..termsOfUseUrl = terms
      ..privacyNoticeUrl = notice;
    await openSignup(tester, h);
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('Kullanım koşullarını'));
    await tester.tapOnText(find.textRange.ofSubstring('aydınlatma metninde'));
    await tester.pumpAndSettle();
    expect(h.launcher.opened, [terms, notice]);
  });

  testWidgets('adresler yoksa metin bağlantısız', (tester) async {
    final h = signedOut();
    await openSignup(tester, h);
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('Kullanım koşullarını'));
    await tester.tapOnText(find.textRange.ofSubstring('aydınlatma metninde'));
    await tester.pumpAndSettle();
    expect(h.launcher.opened, isEmpty);
    expect(find.text('İşletmenizi oluşturun'), findsOneWidget);
  });

  testWidgets('koşullar kabul edilmeden kod gönderilmez', (tester) async {
    final h = signedOut();
    await openSignup(tester, h);
    await fillForm(tester);
    await tapSubmit(tester, 'Doğrulama kodu gönder');

    expect(
      find.text('Devam etmek için kullanım koşullarını kabul edin.'),
      findsOneWidget,
    );
    expect(h.api.to('POST', otpRequest), isEmpty);
  });

  testWidgets('eksik alanlar alan altında yazılır', (tester) async {
    final h = signedOut();
    await openSignup(tester, h);
    await acceptTerms(tester);
    await tapSubmit(tester, 'Doğrulama kodu gönder');

    expect(find.text('Adınızı ve soyadınızı yazın.'), findsOneWidget);
    expect(find.text('İşletme adı en az 2 harf olmalı.'), findsOneWidget);
    expect(
      find.text('Geçerli bir cep telefonu numarası girin.'),
      findsOneWidget,
    );
    expect(h.api.to('POST', otpRequest), isEmpty);
  });

  testWidgets('numara zaten kayıtlıysa işletme açılmaz, girilir', (
    tester,
  ) async {
    final h = signedOut();
    h.api
      ..reply('POST', otpVerify, signedInJson)
      ..reply('GET', '/api/v1/manage/session', ownerSessionJson);
    await openSignup(tester, h);
    await fillForm(tester);
    await acceptTerms(tester);
    await tapSubmit(tester, 'Doğrulama kodu gönder');
    await tester.enterText(find.byType(EditableText).last, '482193');
    await tester.pumpAndSettle();

    expect(h.api.to('POST', signup), isEmpty);
    expect(find.text('Talepleri anında görün'), findsOneWidget);
  });

  testWidgets('girişte hesap yoksa doğrulanmış numarayla kayıt', (
    tester,
  ) async {
    final h = signedOut();
    h.api
      ..reply('POST', otpVerify, {
        'result': 'SignupRequired',
        'signupToken': 'st-2',
      })
      ..reply('POST', signup, signedInJson, status: 201)
      ..reply('GET', '/api/v1/manage/session', ownerSessionJson);
    await h.pumpApp(tester);
    await tester.enterText(find.byType(TextField), '5324187705');
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, '482193');
    await tester.pumpAndSettle();

    expect(find.text('İşletmenizi oluşturun'), findsOneWidget);
    expect(find.text('0532 *** ** 05 numarası doğrulandı.'), findsOneWidget);
    expect(field('Cep telefonunuz'), findsNothing);
    expect(h.store.values['auth.refreshToken'], isNull);

    await fillForm(tester, phone: false);
    await acceptTerms(tester);
    await tapSubmit(tester, 'İşletmeyi oluştur');

    expect(h.api.to('POST', otpRequest), hasLength(1));
    expect(
      h.api.to('POST', signup).single.body,
      containsPair('signupToken', 'st-2'),
    );
    expect(find.text('Talepleri anında görün'), findsOneWidget);
  });

  testWidgets('kayıttan girişe dönülür', (tester) async {
    final h = signedOut();
    await openSignup(tester, h);
    final login = find.textRange.ofSubstring('Giriş yapın');
    await tester.ensureVisible(
      find.textContaining('Giriş yapın', findRichText: true),
    );
    await tester.pumpAndSettle();
    await tester.tapOnText(login);
    await tester.pumpAndSettle();
    expect(find.text('İşim\ncebimde.'), findsOneWidget);
  });
}

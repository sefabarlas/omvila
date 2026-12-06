import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_isletme/shared/image_upload.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: T-160 — Profilim: kendi adı (T-130 kuralı, errors.fullName), giriş
// telefonu salt okunur, unvan yalnız canEditTitle; kayıt If-Match = Profilim
// sürümü; fotoğraf seçilince hemen yüklenir (manageUploadStaffPhoto, If-Match
// aynı sürüm), istemcide PNG/JPG ve 2 MB denetimi, sunucunun errors.photo
// kodları Türkçe; 412'de sürüm yeniden okunur. Personel kaydı yoksa (404)
// Profil başlığı Profilim'e götürmez. T-159 — Ayarlar › İşletme yalnız
// settings.manage ile; logo manageGetBrand sürümüyle If-Match.
void main() {
  const profilePath = '/api/v1/manage/me/profile';
  const photoPath =
      '/api/v1/manage/staff/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5e41/photo';
  const brandPath = '/api/v1/manage/brand';
  const logoPath = '/api/v1/manage/brand/logo';

  PickedImage png({int size = 1024}) {
    final bytes = Uint8List(size)
      ..setAll(0, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
    return PickedImage(bytes: bytes, name: 'IMG_0001.PNG');
  }

  Future<Harness> openProfile(
    WidgetTester tester, {
    Map<String, Object?>? session,
    Map<String, Object?>? profile,
    int profileStatus = 200,
  }) => openTab(
    tester,
    'Profil',
    session: session,
    setup: (api) => api
      ..reply('GET', '/api/v1/manage/me/commission-summary', commissionJson())
      ..reply(
        'GET',
        profilePath,
        profileStatus == 200
            ? (profile ?? myProfileJson())
            : {'code': 'not_found'},
        status: profileStatus,
      ),
  );

  Future<Harness> openMyProfile(
    WidgetTester tester, {
    Map<String, Object?>? session,
    Map<String, Object?>? profile,
  }) async {
    final h = await openProfile(tester, session: session, profile: profile);
    await tapCentered(
      tester,
      find.text(
        ((session ?? ownerSessionJson)['user']! as Map)['fullName']! as String,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profilim'), findsOneWidget);
    return h;
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextField),
  );

  group('Profil başlığı', () {
    testWidgets('personel kaydı varsa Profilim açılır, rozet ve chevron', (
      tester,
    ) async {
      await openProfile(tester);
      expect(find.bySemanticsLabel(RegExp('^Profilim')), findsOneWidget);
      await tapCentered(tester, find.text('Defne Kaya'));
      await tester.pumpAndSettle();
      expect(find.text('Yalnız size ait bilgiler.'), findsOneWidget);
    });

    testWidgets('alt satır: kendi unvanı · şube; unvan boşsa rol adı', (
      tester,
    ) async {
      await openProfile(tester, profile: myProfileJson(title: 'Kuaför'));
      expect(find.text('Kuaför · Kadıköy'), findsOneWidget);
    });

    testWidgets('unvan yoksa rol adı', (tester) async {
      await openProfile(tester, profile: myProfileJson(title: null));
      expect(find.text('İşletme sahibi · Kadıköy'), findsOneWidget);
    });

    testWidgets("personel kaydı yoksa (404) Profilim'e götürmez", (
      tester,
    ) async {
      await openProfile(tester, profileStatus: 404);
      expect(find.bySemanticsLabel(RegExp('^Profilim')), findsNothing);
      await tapCentered(tester, find.text('Defne Kaya'));
      await tester.pumpAndSettle();
      expect(find.text('Yalnız size ait bilgiler.'), findsNothing);
      expect(find.text('Çıkış yap'), findsOneWidget);
    });
  });

  group('Profilim', () {
    testWidgets('yüklenir: ad, biçimli telefon, unvan', (tester) async {
      await openMyProfile(tester);
      expect(
        tester.widget<TextField>(field('Adınız soyadınız')).controller!.text,
        'Defne Kaya',
      );
      final phone = tester.widget<TextField>(field('Cep telefonu'));
      expect(phone.controller!.text, '0532 123 45 67');
      expect(phone.readOnly, isTrue);
      expect(find.text('Giriş numaranız; buradan değişmez'), findsOneWidget);
      final title = tester.widget<TextField>(field('Unvan'));
      expect(title.controller!.text, 'Kurucu · kuaför');
      expect(title.readOnly, isFalse);
      expect(find.text('Personel rolünde salt okunur'), findsNothing);
    });

    testWidgets('Kaydet: If-Match ile ad ve unvan, oturum yenilenir', (
      tester,
    ) async {
      final h = await openMyProfile(tester);
      h.api.on(
        'PATCH',
        profilePath,
        (_) => FakeResponse(
          200,
          myProfileJson(fullName: 'Defne Ak', title: 'Kuaför', version: '8'),
        ),
      );
      final sessions = h.api.to('GET', '/api/v1/manage/session').length;
      await tester.enterText(field('Adınız soyadınız'), '  Defne   Ak ');
      await tester.enterText(field('Unvan'), 'Kuaför');
      await tapCentered(tester, find.text('Kaydet'));
      await tester.pumpAndSettle();
      final patch = h.api.to('PATCH', profilePath).single;
      expect(patch.header('If-Match'), '7');
      expect(patch.body, {'fullName': 'Defne Ak', 'title': 'Kuaför'});
      expect(find.text('Kaydedildi'), findsOneWidget);
      expect(
        h.api.to('GET', '/api/v1/manage/session').length,
        greaterThan(sessions),
      );
    });

    testWidgets('canEditTitle false: unvan salt okunur, güncel değer gider', (
      tester,
    ) async {
      final h = await openMyProfile(
        tester,
        session: staffSessionJson,
        profile: myProfileJson(
          canEditTitle: false,
          fullName: 'Can Yücel',
          title: 'Kuaför',
        ),
      );
      final title = tester.widget<TextField>(field('Unvan'));
      expect(title.readOnly, isTrue);
      expect(find.text('Personel rolünde salt okunur'), findsOneWidget);
      h.api.reply(
        'PATCH',
        profilePath,
        myProfileJson(canEditTitle: false, fullName: 'Can Yücel'),
      );
      await tapCentered(tester, find.text('Kaydet'));
      await tester.pumpAndSettle();
      final patch = h.api.to('PATCH', profilePath).single;
      expect(patch.body, {'fullName': 'Can Yücel', 'title': 'Kuaför'});
    });

    testWidgets('ad kuralı istemcide ve sunucuda (errors.fullName)', (
      tester,
    ) async {
      final h = await openMyProfile(tester);
      await tester.enterText(field('Adınız soyadınız'), 'D');
      await tapCentered(tester, find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Adınızı ve soyadınızı yazın.'), findsOneWidget);
      expect(h.api.to('PATCH', profilePath), isEmpty);

      h.api.reply('PATCH', profilePath, {
        'code': 'validation_failed',
        'errors': {
          'fullName': ['invalid_format'],
        },
      }, status: 400);
      await tester.enterText(field('Adınız soyadınız'), 'Defne Kaya');
      await tapCentered(tester, find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Adınızı ve soyadınızı yalnız harfle yazın; kesme işareti ve tire '
          'kullanabilirsiniz.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('412: mesaj, sürüm yeniden okunur', (tester) async {
      final h = await openMyProfile(tester);
      h.api.reply('PATCH', profilePath, {
        'code': 'precondition_failed',
      }, status: 412);
      final before = h.api.to('GET', profilePath).length;
      await tapCentered(tester, find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text(staleRecordMessage), findsOneWidget);
      expect(h.api.to('GET', profilePath).length, greaterThan(before));
    });

    testWidgets('Fotoğraf yükle: çok parçalı photo, If-Match profil sürümü', (
      tester,
    ) async {
      final h = await openMyProfile(tester);
      h
        ..imagePicker = (() async => png())
        ..api.reply(
          'PUT',
          photoPath,
          staffDetailJson(photoUrl: 'https://img.test/p.jpg'),
        );
      await tapCentered(tester, find.text('Fotoğraf yükle'));
      await tester.pumpAndSettle();
      final put = h.api.to('PUT', photoPath).single;
      expect(put.header('If-Match'), '7');
      expect(put.body! as String, contains('name="photo"'));
      expect(put.body! as String, contains('filename="IMG_0001.png"'));
      expect(put.body! as String, contains('image/png'));
      expect(find.text('Fotoğraf kaydedildi'), findsOneWidget);
    });

    testWidgets('vazgeçilirse istek gitmez', (tester) async {
      final h = await openMyProfile(tester);
      await tapCentered(tester, find.text('Fotoğraf yükle'));
      await tester.pumpAndSettle();
      expect(h.api.to('PUT', photoPath), isEmpty);
    });

    group('yükleme hataları', () {
      testWidgets('PNG/JPG değilse istemcide durur', (tester) async {
        final h = await openMyProfile(tester);
        h.imagePicker = () async => PickedImage(
          bytes: Uint8List.fromList('GIF89a....'.codeUnits),
          name: 'a.gif',
        );
        await tapCentered(tester, find.text('Fotoğraf yükle'));
        await tester.pumpAndSettle();
        expect(find.text('Fotoğraf PNG veya JPG olmalı.'), findsOneWidget);
        expect(h.api.to('PUT', photoPath), isEmpty);
      });

      testWidgets('2 MB üstü istemcide durur', (tester) async {
        final h = await openMyProfile(tester);
        h.imagePicker = () async => png(size: ImageUploadLimits.maxBytes + 1);
        await tapCentered(tester, find.text('Fotoğraf yükle'));
        await tester.pumpAndSettle();
        expect(find.text('Fotoğraf en fazla 2 MB olabilir.'), findsOneWidget);
        expect(h.api.to('PUT', photoPath), isEmpty);
      });

      testWidgets('sunucu too_small', (tester) async {
        final h = await openMyProfile(tester);
        h
          ..imagePicker = (() async => png())
          ..api.reply('PUT', photoPath, {
            'code': 'validation_failed',
            'errors': {
              'photo': ['too_small'],
            },
          }, status: 400);
        await tapCentered(tester, find.text('Fotoğraf yükle'));
        await tester.pumpAndSettle();
        expect(
          find.text('Fotoğraf en az 400 × 400 piksel olmalı.'),
          findsOneWidget,
        );
      });

      testWidgets('412: mesaj ve sürüm yeniden okunur', (tester) async {
        final h = await openMyProfile(tester);
        h
          ..imagePicker = (() async => png())
          ..api.reply('PUT', photoPath, {
            'code': 'precondition_failed',
          }, status: 412);
        final before = h.api.to('GET', profilePath).length;
        await tapCentered(tester, find.text('Fotoğraf yükle'));
        await tester.pumpAndSettle();
        expect(find.text(staleRecordMessage), findsOneWidget);
        expect(h.api.to('GET', profilePath).length, greaterThan(before));
      });
    });
  });

  group('Ayarlar › İşletme (logo var)', () {
    final logoSession = {
      ...ownerSessionJson,
      'brand': {
        ...ownerSessionJson['brand']! as Map<String, Object?>,
        'logoUrl': 'https://img.test/brand-logos/l.png',
      },
    };

    Future<Harness> openSettings(WidgetTester tester) async {
      final h = await openProfile(tester, session: logoSession);
      await tester.tap(find.byTooltip('Ayarlar'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('Logoyu değiştir ve Kaldır; Logo yükle yok', (tester) async {
      await openSettings(tester);
      expect(find.text('Logoyu değiştir'), findsOneWidget);
      expect(find.text('Kaldır'), findsOneWidget);
      expect(find.text('Logo yükle'), findsNothing);
      expect(
        find.text(
          'PNG veya JPG · en az 400 × 400 piksel · en fazla 2 MB. Logo yokken '
          'baş harfler ve yalnız Logo yükle görünür.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Kaldır: marka sürümü If-Match, baş harfler ve Logo yükle', (
      tester,
    ) async {
      final h = await openSettings(tester);
      h.api
        ..reply('GET', brandPath, brandJson(logoUrl: 'https://img.test/l.png'))
        ..reply('DELETE', logoPath, brandJson(version: '4'));
      await tapCentered(tester, find.text('Kaldır'));
      await tester.pumpAndSettle();
      final delete = h.api.to('DELETE', logoPath).single;
      expect(delete.header('If-Match'), '3');
      expect(find.text('Logo kaldırıldı'), findsOneWidget);
      expect(find.text('Logo yükle'), findsOneWidget);
      expect(find.text('Kaldır'), findsNothing);
      expect(find.text('KD'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('Kaldır 412: mesaj, logo kalır', (tester) async {
      final h = await openSettings(tester);
      h.api
        ..reply('GET', brandPath, brandJson())
        ..reply('DELETE', logoPath, {
          'code': 'precondition_failed',
        }, status: 412);
      await tapCentered(tester, find.text('Kaldır'));
      await tester.pumpAndSettle();
      expect(find.text(staleRecordMessage), findsOneWidget);
      expect(find.text('Kaldır'), findsOneWidget);
    });

    testWidgets('Logoyu değiştir: yükler', (tester) async {
      final h = await openSettings(tester);
      h
        ..imagePicker = (() async => png())
        ..api.reply('GET', brandPath, brandJson())
        ..api.reply(
          'PUT',
          logoPath,
          brandJson(version: '4', logoUrl: 'https://img.test/l2.png'),
        );
      await tapCentered(tester, find.text('Logoyu değiştir'));
      await tester.pumpAndSettle();
      expect(h.api.to('PUT', logoPath).single.header('If-Match'), '3');
      expect(find.text('Logo kaydedildi'), findsOneWidget);
    });
  });

  group('Ayarlar › İşletme', () {
    Future<Harness> openSettings(
      WidgetTester tester, {
      Map<String, Object?>? session,
    }) async {
      final h = await openProfile(tester, session: session);
      await tester.tap(find.byTooltip('Ayarlar'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets(
      'settings.manage ile görünür: logo yokken baş harfler, metinler',
      (
        tester,
      ) async {
        await openSettings(tester);
        expect(find.text('Uygulama ve işletme ayarları.'), findsOneWidget);
        expect(find.text('İşletme'), findsOneWidget);
        expect(find.text('İşletme logosu'), findsOneWidget);
        expect(find.text('KD'), findsOneWidget);
        expect(find.text('Logo yükle'), findsOneWidget);
        expect(find.text('Kaldır'), findsNothing);
        expect(find.text('Logoyu değiştir'), findsNothing);
        expect(
          find.text('PNG veya JPG · en az 400 × 400 piksel · en fazla 2 MB.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('settings.manage yoksa gizli', (tester) async {
      await openSettings(tester, session: staffSessionJson);
      expect(find.text('İşletme logosu'), findsNothing);
      expect(find.text('Logo yükle'), findsNothing);
      expect(find.text('Tema'), findsOneWidget);
    });

    testWidgets('Logo yükle: marka sürümü If-Match, oturum yenilenir', (
      tester,
    ) async {
      final h = await openSettings(tester);
      h
        ..imagePicker = (() async => png())
        ..api.reply('GET', brandPath, brandJson())
        ..api.reply(
          'PUT',
          logoPath,
          brandJson(version: '4', logoUrl: 'https://img.test/l.png'),
        );
      final sessions = h.api.to('GET', '/api/v1/manage/session').length;
      await tapCentered(tester, find.text('Logo yükle'));
      await tester.pumpAndSettle();
      final put = h.api.to('PUT', logoPath).single;
      expect(put.header('If-Match'), '3');
      expect(put.body! as String, contains('name="logo"'));
      expect(find.text('Logo kaydedildi'), findsOneWidget);
      expect(
        h.api.to('GET', '/api/v1/manage/session').length,
        greaterThan(sessions),
      );
    });

    testWidgets('logo hataları: istemci ve sunucu', (tester) async {
      final h = await openSettings(tester);
      h.imagePicker = () async => png(size: ImageUploadLimits.maxBytes + 1);
      await tapCentered(tester, find.text('Logo yükle'));
      await tester.pumpAndSettle();
      expect(find.text('Logo en fazla 2 MB olabilir.'), findsOneWidget);
      expect(h.api.to('PUT', logoPath), isEmpty);

      h
        ..imagePicker = (() async => png())
        ..api.reply('GET', brandPath, brandJson())
        ..api.reply('PUT', logoPath, {
          'code': 'validation_failed',
          'errors': {
            'logo': ['invalid_format'],
          },
        }, status: 400);
      await tapCentered(tester, find.text('Logo yükle'));
      await tester.pumpAndSettle();
      expect(find.text('Logo PNG veya JPG olmalı.'), findsOneWidget);
    });
  });
}

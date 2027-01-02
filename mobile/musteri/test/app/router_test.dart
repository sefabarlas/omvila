import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/app/router.dart';
import 'package:omvila_musteri/features/brands/data/brands_repository.dart';
import 'package:omvila_musteri/features/notifications/presentation/bildirimler_ekrani.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/booking_fixtures.dart';
import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/harness.dart';
import '../helpers/hesap_fixtures.dart';

const _banner = "Bildirimler kapalı. Hatırlatmalar WhatsApp'tan gelecek.";

Future<TestDeps> _start(
  WidgetTester tester, {
  Map<String, String>? store,
  String? location,
  FakeBrandsRepository? brands,
  FakeAppointmentsRepository? appointments,
  FakeWaitlistRepository? waitlist,
  FakeBookingRepository? booking,
}) async {
  usePhone(tester);
  final deps = TestDeps(
    store: store,
    brands: brands,
    appointments: appointments,
    waitlist: waitlist,
    booking:
        booking ?? FakeBookingRepository(catalogValue: kuaforDefneKatalog()),
  );
  final container = deps.container();
  addTearDown(container.dispose);
  await tester.pumpWidget(routedApp(container));
  await tester.pump();
  if (location != null) {
    container.read(routerProvider).go(location);
  }

  await tester.pumpAndSettle();
  return deps;
}

void main() {
  ThemeMode themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  testWidgets('tema: kayıt yoksa sistem, kayıtlı tercih uygulanır', (
    tester,
  ) async {
    await _start(tester);
    expect(themeMode(tester), ThemeMode.system);
    await _start(tester, store: {'tema': 'koyu'});
    expect(themeMode(tester), ThemeMode.dark);
  });

  testWidgets('oturum yoksa Giriş', (tester) async {
    await _start(tester);
    expect(find.text('Kod gönder'), findsOneWidget);
  });

  testWidgets('oturum açıksa Randevularım ve sekmeler', (tester) async {
    await _start(tester, store: signedInStore());
    expect(find.text('Merhaba Merve'), findsOneWidget);
    expect(find.byType(YuzenSekmeCubugu), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Paketlerim'));
    await tester.pumpAndSettle();
    expect(find.text('Henüz paketiniz yok'), findsOneWidget);
  });

  testWidgets('ilk açılışta bildirim izni, "Şimdi değil" şerit bırakır', (
    tester,
  ) async {
    await _start(tester, store: signedInStore(asked: false));
    expect(find.text('Randevunuzu kaçırmayın'), findsOneWidget);
    await tester.tap(find.text('Şimdi değil'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba Merve'), findsOneWidget);
    expect(find.text(_banner), findsOneWidget);
  });

  testWidgets('tanımsız adres "Bu bağlantı geçersiz"', (tester) async {
    await _start(tester, store: signedInStore(), location: '/x/y/z');
    expect(find.text('Bu bağlantı geçersiz'), findsOneWidget);
    await tester.tap(find.text('Randevularıma git'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba Merve'), findsOneWidget);
  });

  testWidgets(
    'tanıtım sitesi adresi tarayıcıda açılır, uygulama Randevularım',
    (tester) async {
      final deps = await _start(
        tester,
        store: signedInStore(),
        location: '/fiyatlar/',
      );
      expect(deps.external.webPages, [
        Uri.parse('https://omvila.com.tr/fiyatlar'),
      ]);
      expect(find.text('Merhaba Merve'), findsOneWidget);
      expect(find.text('Bu bağlantı geçersiz'), findsNothing);
    },
  );

  testWidgets('bekleme teklifi bağlantısı /b/ teklifi açar', (tester) async {
    await _start(
      tester,
      store: signedInStore(),
      location: '/b/ABC123',
      waitlist: FakeWaitlistRepository(offerValue: teklif()),
    );
    expect(find.text('Beklediğiniz saat boşaldı'), findsOneWidget);
    expect(find.text('12:48'), findsOneWidget);
  });

  testWidgets('zil Bildirimler ekranını açar', (tester) async {
    await _start(tester, store: signedInStore());
    await tester.tap(find.byType(BildirimZili));
    await tester.pumpAndSettle();
    expect(find.text('Bildiriminiz yok'), findsOneWidget);
  });

  testWidgets('/r/ müşterinin randevusunu açar', (tester) async {
    final repo = FakeAppointmentsRepository(home: doluHome, detail: detay())
      ..byCode = {'ABC123': detay()};
    await _start(
      tester,
      store: signedInStore(),
      location: '/r/ABC123',
      appointments: repo,
    );
    expect(find.text('Moda Cad. 42, Kadıköy'), findsOneWidget);
    expect(find.text('Randevuyu iptal et'), findsOneWidget);
  });

  testWidgets('/r/ kodu müşterinin değilse "Bu randevu bulunamadı"', (
    tester,
  ) async {
    await _start(tester, store: signedInStore(), location: '/r/BASKA1');
    // Durumlar.png § Bağlantı geçersiz · randevu bağlantısı.
    expect(find.text('Bu randevu bulunamadı'), findsOneWidget);
    expect(
      find.text(
        'Bağlantının süresi dolmuş ya da randevu iptal edilmiş olabilir.',
      ),
      findsOneWidget,
    );
    expect(find.text('Bu bağlantı geçersiz'), findsNothing);
    expect(find.text('Randevularıma git'), findsOneWidget);
  });

  testWidgets('/d/ değerlendirme ekranını açar', (tester) async {
    final repo = FakeAppointmentsRepository(home: doluHome)
      ..review = degerlendirme(code: 'D1');
    await _start(
      tester,
      store: signedInStore(),
      location: '/d/D1',
      appointments: repo,
    );
    expect(find.text("Kuaför Defne'de nasıldı?"), findsOneWidget);
  });

  testWidgets('girişsiz /r/ bağlantısı girişten sonra açılır', (tester) async {
    await _start(tester, location: '/r/ABC123');
    expect(find.text('Kod gönder'), findsOneWidget);
  });

  testWidgets(
    'işletme bağlantısı işletmeyi ekler ve hizmet seçimini açar; geri '
    'Randevularım',
    (tester) async {
      final deps = await _start(
        tester,
        store: signedInStore(),
        location: '/kuafor-defne',
        brands: FakeBrandsRepository(brands: [brand('Kuaför Defne')]),
      );
      expect(deps.brands.saved, [('kuafor-defne', BrandSource.link)]);
      expect(find.text('Hizmet seçin'), findsOneWidget);
      expect(find.text('Kuaför Defne'), findsOneWidget);

      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      expect(find.text('Merhaba Merve'), findsOneWidget);
      expect(deps.brands.saved, hasLength(1));
    },
  );

  testWidgets('açık uygulamada aynı bağlantı yeniden hizmet seçimini açar', (
    tester,
  ) async {
    await _start(
      tester,
      store: signedInStore(),
      location: '/kuafor-defne',
      brands: FakeBrandsRepository(brands: [brand('Kuaför Defne')]),
    );
    GoRouter.of(tester.element(find.text('Hizmet seçin'))).go('/kuafor-defne');
    await tester.pumpAndSettle();
    expect(find.text('Hizmet seçin'), findsOneWidget);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba Merve'), findsOneWidget);
  });

  testWidgets('online randevusu kapalı işletmenin bağlantısı yalnız ekler', (
    tester,
  ) async {
    final deps = await _start(
      tester,
      store: signedInStore(),
      location: '/kuafor-defne',
      brands: FakeBrandsRepository(
        brands: [brand('Kuaför Defne', bookingEnabled: false)],
      ),
    );
    expect(deps.brands.saved, [('kuafor-defne', BrandSource.link)]);
    expect(find.text('Merhaba Merve'), findsOneWidget);
    expect(
      find.text('Kuaför Defne İşletmelerim listesine eklendi.'),
      findsOneWidget,
    );
  });

  group('birden çok şubeli işletmenin bağlantısı', () {
    Future<void> open(WidgetTester tester) => _start(
      tester,
      store: signedInStore(),
      location: '/kuafor-defne',
      brands: FakeBrandsRepository(
        brands: [
          brand(
            'Kuaför Defne',
            branches: [
              MeBranchRef(id: 'br-1', name: 'Kadıköy', district: 'Kadıköy'),
              MeBranchRef(id: 'br-2', name: 'Moda', district: 'Kadıköy'),
            ],
          ),
        ],
      ),
    );

    testWidgets('şubeyi sorar, seçilince hizmet seçimini açar', (tester) async {
      await open(tester);
      expect(find.text('Hangi şube?'), findsOneWidget);

      await tester.tap(find.text('Moda'));
      await tester.pumpAndSettle();
      expect(
        find.text('Moda şubesi · birden fazla seçebilirsiniz'),
        findsOneWidget,
      );
    });

    testWidgets('şube seçilmeden kapatılırsa Randevularım', (tester) async {
      await open(tester);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('Merhaba Merve'), findsOneWidget);
      expect(
        find.text('Kuaför Defne İşletmelerim listesine eklendi.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('bulunmayan işletme bağlantısı geçersiz', (tester) async {
    await _start(
      tester,
      store: signedInStore(),
      location: '/yok-boyle-salon',
      brands: FakeBrandsRepository()
        ..saveError = const ApiProblem(status: 404, code: 'not_found'),
    );
    expect(find.text('Bu bağlantı geçersiz'), findsOneWidget);
  });

  testWidgets('girişsiz açılan işletme bağlantısına girişten sonra dönülür', (
    tester,
  ) async {
    final deps = await _start(
      tester,
      location: '/kuafor-defne',
      brands: FakeBrandsRepository(brands: [brand('Kuaför Defne')]),
    );
    expect(find.text('Kod gönder'), findsOneWidget);
    expect(deps.brands.saved, isEmpty);

    await tester.enterText(find.byType(TextField), '5326112467');
    await tester.pump();
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '482193');
    await tester.pumpAndSettle();
    expect(find.text('Randevunuzu kaçırmayın'), findsOneWidget);
    await tester.tap(find.text('Bildirimlere izin ver'));
    await tester.pumpAndSettle();
    expect(deps.brands.saved, [('kuafor-defne', BrandSource.link)]);
    expect(find.text('Hizmet seçin'), findsOneWidget);
  });
}

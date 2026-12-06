import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_musteri/features/appointments/presentation/degerlendir_ekrani.dart';
import 'package:omvila_musteri/features/appointments/presentation/randevu_detay_ekrani.dart';
import 'package:omvila_musteri/features/booking/domain/booking_draft.dart';
import 'package:omvila_musteri/features/booking/presentation/personel_ekrani.dart';
import 'package:omvila_musteri/features/booking/presentation/salon_secimi_ekrani.dart';
import 'package:omvila_musteri/features/profile/presentation/profil_ekrani.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/booking_fixtures.dart';
import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/harness.dart';

// Salon logosu (T-159) ve personel fotoğrafı (T-160): adres varsa baş
// harflerin yerine görsel; adres yoksa ve görsel yüklenemezse baş harfler.

const _logo = 'https://img.test/brand-logos/kuafor-defne.png';
const _foto = 'https://img.test/staff-photos/defne.jpg';

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  TestDeps deps, {
  BookingDraft? draft,
}) async {
  usePhone(tester);
  await tester.pumpWidget(
    screenApp(
      screen,
      deps,
      extraOverrides: [if (draft != null) seedBooking(draft)],
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump();
  }
}

Iterable<String> _imageUrls(WidgetTester tester) => tester
    .widgetList<Image>(find.byType(Image))
    .map((i) => i.image)
    .whereType<NetworkImage>()
    .map((i) => i.url);

/// Test ortamında ağ yok: istek hata verir, yerine baş harfler çizilir.
Future<void> _failImages(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

void main() {
  group('Hangi salon? (YRSalon)', () {
    testWidgets('logo adresi varsa logo, yoksa baş harfler', (tester) async {
      await _pump(
        tester,
        const SalonSecimiEkrani(),
        TestDeps(
          brands: FakeBrandsRepository(
            brands: [
              brand('Kuaför Defne', logoUrl: _logo),
              brand('Nail Studio', slug: 'nail-studio'),
            ],
          ),
        ),
      );
      expect(_imageUrls(tester), [_logo]);
      // Logosuz salon baş harfle.
      expect(find.text('NS'), findsOneWidget);
    });

    testWidgets('logo yüklenemezse baş harfler', (tester) async {
      await _pump(
        tester,
        const SalonSecimiEkrani(),
        TestDeps(
          brands: FakeBrandsRepository(
            brands: [brand('Kuaför Defne', logoUrl: _logo)],
          ),
        ),
      );
      await _failImages(tester);
      expect(find.text('KD'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Profil > Salonlarım: logo veya baş harfler', (tester) async {
    await _pump(
      tester,
      const ProfilEkrani(),
      TestDeps(
        brands: FakeBrandsRepository(
          brands: [
            brand('Kuaför Defne', logoUrl: _logo),
            brand('Nail Studio', slug: 'nail-studio'),
          ],
        ),
      ),
    );
    expect(_imageUrls(tester), [_logo]);
    expect(find.text('NS'), findsOneWidget);
  });

  testWidgets('Kimden olsun? (YRPersonel): personel fotoğrafı', (
    tester,
  ) async {
    await _pump(
      tester,
      const PersonelEkrani(),
      TestDeps(
        booking: FakeBookingRepository(
          catalogValue: kuaforDefneKatalog(defnePhotoUrl: _foto),
        ),
      ),
      draft: taslak(services: ['kesim']),
    );
    final avatars = tester.widgetList<OmvilaAvatar>(find.byType(OmvilaAvatar));
    expect(
      {for (final a in avatars) a.ad: a.fotoUrl},
      {
        'Defne Kaya': _foto,
        'Zeynep Aksoy': null,
        'Mert Demir': null,
      },
    );
    expect(_imageUrls(tester), [_foto]);
    expect(find.text('ZA'), findsOneWidget);
    await _failImages(tester);
    expect(find.text('DK'), findsOneWidget);
  });

  testWidgets('Randevu detayı: salon logosu', (tester) async {
    await _pump(
      tester,
      const RandevuDetayEkrani(id: 'a1'),
      TestDeps(
        appointments: FakeAppointmentsRepository(detail: detay(logoUrl: _logo)),
      ),
    );
    expect(_imageUrls(tester), [_logo]);
  });

  testWidgets('Değerlendir: salon logosu ve personel fotoğrafı', (
    tester,
  ) async {
    await _pump(
      tester,
      const DegerlendirEkrani(accessCode: 'D1'),
      TestDeps(
        appointments: FakeAppointmentsRepository()
          ..review = degerlendirme(
            code: 'D1',
            brandLogoUrl: _logo,
            staffPhotoUrl: _foto,
          ),
      ),
    );
    expect(_imageUrls(tester), unorderedEquals([_logo, _foto]));
    await _failImages(tester);
    expect(find.text('KD'), findsOneWidget);
    expect(find.text('DK'), findsOneWidget);
  });

  testWidgets('Değerlendir: adres yoksa baş harfler, resim yok', (
    tester,
  ) async {
    await _pump(
      tester,
      const DegerlendirEkrani(appointmentId: 'g1'),
      TestDeps(
        appointments: FakeAppointmentsRepository()..review = degerlendirme(),
      ),
    );
    expect(_imageUrls(tester), isEmpty);
    expect(find.text('KD'), findsOneWidget);
    expect(find.text('DK'), findsOneWidget);
  });
}

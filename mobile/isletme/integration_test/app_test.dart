import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/app/app.dart';
import 'package:omvila_isletme/shared/ui.dart';

import 'prism.dart';

// Uçtan uca (giriş, Bugün, randevu detayı, Profilim): gerçek uygulama,
// router ve depolar, Prism mock (docs/standartlar/test-stratejisi.md). Çalıştırma: mobile/isletme/AGENTS.md
// § Komutlar. Veriler sözleşme örneklerinden gelir; Prism durumsuzdur, her
// randevu ayrıntısı sözleşmedeki Geldi örneğidir (Selin Öztürk, Boya ve Fön).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('giriş → Bugün → randevu detayı', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: prismOverrides(),
        retry: (_, _) => null,
        child: const IsletmeApp(),
      ),
    );
    await settleNetwork(tester, until: find.text('Kod gönder'));

    // Giriş: telefon → SMS kodu (manageRequestOtp, manageVerifyOtp,
    // manageGetSession); kod altı hane olunca kendiliğinden gönderilir.
    await tester.enterText(find.byType(TextField), '05550001234');
    await tester.pump();
    await tapText(tester, 'Kod gönder', expect: 'Kodu girin');
    await tester.enterText(find.byType(TextField).first, '123456');
    await settleNetwork(tester, until: find.text('Şimdi değil'));
    expect(find.text('Talepleri anında görün'), findsOneWidget);

    // Prism'in örnek markası kurulumda (Onboarding): Bugün'de kurulum kartı
    // (manageGetOnboarding); "Sonra yaparım" kartı erteler.
    await tapText(tester, 'Şimdi değil', expect: 'Hoş geldiniz');
    await tapText(tester, 'Sonra yaparım', expect: 'Gün akışı');

    // Bugün (manageGetToday); sahipte bento Genel bakıştan (MainSahip,
    // manageGetOverview, report.view). Genel bakış ayrı istektir, gün akışından
    // sonra gelebilir.
    await settleNetwork(tester, until: find.text('BUGÜNKÜ CİRO'));
    expect(find.text('Çarşamba 25 Kasım · Kadıköy'), findsOneWidget);
    expect(find.text('BUGÜNKÜ CİRO'), findsOneWidget);
    expect(find.text('SIRADAKİ'), findsNothing);
    expect(
      find.text(
        'Bildirimler kapalı. Onay bekleyen talepleri kaçırabilirsiniz.',
      ),
      findsOneWidget,
    );

    // Randevu detayı (manageGetAppointment).
    await tapText(tester, 'Selin Öztürk', expect: 'Hizmetler');
    expect(find.text('Randevu'), findsOneWidget);
    expect(find.text('Toplam'), findsOneWidget);
    expect(find.text('Tamamla ve ödeme al'), findsOneWidget);

    // Menü → Profilim (manageGetMyProfile, T-160).
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Menü(,|$)')));
    await settleNetwork(
      tester,
      until: find.bySemanticsLabel(RegExp('^Profilim')),
    );
    await tester.tap(find.bySemanticsLabel(RegExp('^Profilim')));
    await settleNetwork(tester, until: find.text('0532 123 45 67'));
    expect(find.text('Yalnız size ait bilgiler.'), findsOneWidget);
    expect(find.text('Kurucu · kuaför'), findsOneWidget);
    expect(find.text('Giriş numaranız; buradan değişmez'), findsOneWidget);
  });

  // Dilim 10 kabul kriteri 11: kayıt → kurulum → ilk randevu → tamamla ve
  // ödeme al → Kasa. Kayıtlı olmayan numara için manageVerifyOtp'nin
  // `kayitGerekli` örneği istenir; Prism durumsuz olduğundan oluşturulan
  // randevunun ayrıntısı sözleşmedeki Geldi örneğidir (Selin Öztürk).
  testWidgets('kayıt → kurulum → ilk randevu → ödeme al → Kasa', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: prismOverrides(
          examples: {'/api/v1/manage/auth/otp/verify': 'kayitGerekli'},
        ),
        retry: (_, _) => null,
        child: const IsletmeApp(),
      ),
    );
    await settleNetwork(tester, until: find.text('Kod gönder'));

    // Kayıt (manageRequestOtp purpose Signup, manageVerifyOtp →
    // SignupRequired, manageSignup, manageGetSession).
    await tester.tapOnText(find.textRange.ofSubstring('İşletmenizi oluşturun'));
    await tester.pumpAndSettle();
    Finder field(String label) => find.descendant(
      of: find.widgetWithText(LabeledField, label),
      matching: find.byType(TextField),
    );
    await tester.enterText(field('Adınız soyadınız'), 'Defne Kaya');
    await tester.enterText(field('İşletme adı'), 'Kuaför Defne');
    await tester.tap(find.text('Kuaför'));
    await tester.enterText(field('Cep telefonunuz'), '532 418 77 05');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tapText(tester, 'Doğrulama kodu gönder', expect: 'İşletmeyi oluştur');
    await tester.enterText(find.byType(EditableText).last, '123456');
    await settleNetwork(tester, until: find.text('Şimdi değil'));

    // Kurulum kartı (manageGetOnboarding) → Çalışma saatleri
    // (manageGetWorkingHours, manageUpdateWorkingHours).
    await tapText(tester, 'Şimdi değil', expect: 'Hoş geldiniz');
    expect(find.text('İLK RANDEVUNUZA 4 ADIM'), findsOneWidget);
    await tapText(tester, 'Çalışma saatlerinizi girin', expect: 'Kaydet');
    await tapText(tester, 'Kaydet', expect: 'Kaydedildi');
    await tester.tap(find.byTooltip('Geri'));
    await settleNetwork(tester, until: find.text('Hoş geldiniz'));
    await tapText(tester, 'Sonra yaparım', expect: 'Gün akışı');

    // İlk randevu (manageSearchCustomers, manageSearchSlots,
    // manageCreateAppointment) → ayrıntı.
    await tapText(tester, 'Randevu', expect: 'Nasıl geldi?');
    await tester.enterText(find.byType(TextField).first, 'Sel');
    await tester.pump(const Duration(milliseconds: 400));
    await settleNetwork(tester, until: find.text('Selin Öztürk'));
    await tapText(tester, 'Selin Öztürk', expect: 'Saç kesimi · 45 dk');
    await tapText(tester, 'Saç kesimi · 45 dk', expect: '14:00');
    await tapText(tester, '14:00', expect: 'Oluştur');
    await tapText(tester, 'Oluştur', expect: 'Tamamla ve ödeme al');
    expect(find.text('Selin Öztürk'), findsWidgets);

    // Tamamla ve ödeme al (manageCompleteAppointment): kapora düşülmüş tutar.
    await tapText(
      tester,
      'Tamamla ve ödeme al',
      expect: '1.240\u00a0₺ al ve tamamla',
    );
    expect(find.text('Kapora (havale)'), findsOneWidget);
    await tapText(
      tester,
      '1.240\u00a0₺ al ve tamamla',
      expect: 'Randevu tamamlandı, ödeme kasaya işlendi.',
    );

    // Kasa (manageGetCashDay). Bildirim şeridi sekme çubuğunun üstünde kalır.
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .clearSnackBars();
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Menü(,|$)')));
    await settleNetwork(tester, until: find.text('Kasa'));
    await tapText(tester, 'Kasa', expect: 'Günü kapat');
    expect(find.text('Selin Öztürk'), findsWidgets);
  });
}

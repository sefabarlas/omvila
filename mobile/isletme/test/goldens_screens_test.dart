import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/customers/data/customer_repository.dart';
import 'package:omvila_isletme/features/customers/data/rebook_repository.dart';
import 'package:omvila_isletme/features/customers/presentation/customer_card_screen.dart';
import 'package:omvila_isletme/features/customers/presentation/customer_tabs.dart';
import 'package:omvila_isletme/features/customers/presentation/customers_screen.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/notifications/data/notification_repository.dart';
import 'package:omvila_isletme/features/notifications/presentation/notifications_screen.dart';
import 'package:omvila_isletme/features/profile/data/profile_repository.dart';
import 'package:omvila_isletme/features/profile/presentation/commission_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/my_profile_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/notification_settings_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/profile_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/settings_screen.dart';
import 'package:omvila_isletme/features/setup/data/business_repository.dart';
import 'package:omvila_isletme/features/setup/data/gallery_repository.dart';
import 'package:omvila_isletme/features/setup/data/hours_repository.dart';
import 'package:omvila_isletme/features/setup/data/rules_repository.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/features/setup/data/share_images.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/setup/data/time_off.dart';
import 'package:omvila_isletme/features/setup/presentation/booking_page_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/booking_rules_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/business_info_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/deposit_account_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/gallery_card.dart';
import 'package:omvila_isletme/features/setup/presentation/service_dialogs.dart';
import 'package:omvila_isletme/features/setup/presentation/service_edit_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/service_templates_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/services_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/special_day_sheet.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_detail_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_hours_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_info_sheet.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_new_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_services_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart';
import 'package:omvila_isletme/features/setup/presentation/stage_sheet.dart';
import 'package:omvila_isletme/features/setup/presentation/time_off_sheet.dart';
import 'package:omvila_isletme/features/setup/presentation/working_hours_screen.dart';
import 'package:omvila_isletme/features/shell/presentation/app_shell.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_isletme/features/walk_ins/data/walk_in_repository.dart';
import 'package:omvila_isletme/features/walk_ins/presentation/walk_in_screen.dart';
import 'package:omvila_isletme/features/walk_ins/presentation/walk_in_sheets.dart';
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_crop_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import 'features/rebook_test.dart' show rebookRowJson;
import 'helpers/appointment_fixtures.dart';
import 'helpers/cash_fixtures.dart';
import 'helpers/fake_api.dart' show MemoryKeyValueStore;
import 'helpers/fake_cropper.dart';
import 'helpers/fixtures.dart';
import 'helpers/hints.dart';
import 'helpers/review_fixtures.dart';
import 'helpers/screen_fixtures.dart';
import 'helpers/screen_golden.dart';

// Kural: dilim-05 KK11 — Sira, SiraBos, SiraEkle, Musteriler,
// MusterilerAramaYok, MusterilerBos, MusteriKarti, MusteriKartiYeni,
// Bildirimler, BildirimlerBos, Profil, Profilim, FotografKirp, Ayarlar
// (logolu ve logosuz), LogoKirp, GaleriKirp,
// BildirimAyar açık/koyu ve 1.3× yazı
// ölçeğinde golden (design/ekranlar/isletme-uygulamasi/ ile karşılaştırma).
void main() {
  final clock = FixedClock.parse('2026-11-25T09:10:00Z');

  List<Override> base({
    Map<String, Object?> sessionJson = ownerSessionJson,
    int unread = 3,
  }) => [
    clockProvider.overrideWithValue(clock),
    authControllerProvider.overrideWith(() => FixedAuth(session(sessionJson))),
    // Sekme çubuğundaki okunmamış rozeti (sunucunun unreadCount'u).
    unreadNotificationCountProvider.overrideWith((ref) => unread),
  ];

  List<Override> catalog() => [
    servicesProvider.overrideWith(
      (ref, id) => [
        for (final s in servicesJson()['items']! as List<Object?>)
          Service.fromJson(s! as Map<String, dynamic>),
      ],
    ),
    staffProvider.overrideWith(
      (ref, id) => [
        for (final s in staffJson()['items']! as List<Object?>)
          StaffSummary.fromJson(s! as Map<String, dynamic>),
      ],
    ),
  ];

  List<Override> queue({bool empty = false}) => [
    ...base(),
    walkInQueueProvider.overrideWith(
      (ref, id) => WalkInQueue.fromJson(walkInQueueJson(empty: empty)),
    ),
  ];

  screenGoldenTest(
    'Sıra',
    fileName: 'sira',
    overrides: queue(),
    builder: (_) => const WalkInScreen(),
  );

  screenGoldenTest(
    'Sıra: ipucu',
    fileName: 'sira_ipucu',
    overrides: [...queue(), noHintsSeen],
    builder: (_) => const WalkInScreen(),
  );

  screenGoldenTest(
    'Sıra boş',
    fileName: 'sira_bos',
    overrides: queue(empty: true),
    builder: (_) => const WalkInScreen(),
  );

  screenGoldenTest(
    'Sıraya ekle',
    fileName: 'sira_ekle',
    overrides: [...base(), ...catalog()],
    builder: (context) {
      final r = context.omvilaRenkler;
      return ColoredBox(
        color: r.ustKatman,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: r.zeminYukseltilmis,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(OmvilaKose.koseXl),
              ),
            ),
            child: SheetBody(
              child: WalkInAddForm(
                branchId: branchId,
                queue: WalkInQueue.fromJson(walkInQueueJson()),
              ),
            ),
          ),
        ),
      );
    },
  );

  List<Override> customers(Map<String, Object?> json) => [
    ...base(),
    customerListProvider.overrideWithBuild(
      (ref, notifier) => CustomerPage(
        ManageListCustomers200Response.fromJson(json).items,
        null,
      ),
    ),
  ];

  screenGoldenTest(
    'Müşteriler',
    fileName: 'musteriler',
    overrides: customers(customerListJson()),
    builder: (_) =>
        const AppShell(location: '/musteriler', child: CustomersScreen()),
  );

  List<Override> rebook(List<Map<String, Object?>> rows) => [
    ...customers(customerListJson()),
    rebookDueProvider.overrideWith(
      (ref) => [for (final r in rows) RebookDueCustomer.fromJson(r)],
    ),
  ];

  screenGoldenTest(
    'Müşteriler tekrar zamanı',
    fileName: 'musteriler_tekrar',
    overrides: rebook([
      rebookRowJson(),
      rebookRowJson(
        id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5c02',
        name: 'Oya Tekin',
        interval: 56,
        overdue: 21,
      ),
    ]),
    builder: (_) => const AppShell(
      location: '/musteriler',
      child: CustomersScreen(initialRebook: true),
    ),
  );

  screenGoldenTest(
    'Müşteriler tekrar zamanı boş',
    fileName: 'musteriler_tekrar_bos',
    overrides: rebook(const []),
    builder: (_) => const AppShell(
      location: '/musteriler',
      child: CustomersScreen(initialRebook: true),
    ),
  );

  screenGoldenTest(
    'Müşteriler arama sonuçsuz',
    fileName: 'musteriler_arama_yok',
    overrides: customers(emptyPageJson),
    builder: (_) => const AppShell(
      location: '/musteriler',
      child: CustomersScreen(
        initialQuery: 'Kaan Yıl',
        initialFilter: CustomerFilter.withPackage,
      ),
    ),
  );

  screenGoldenTest(
    'Müşteriler boş',
    fileName: 'musteriler_bos',
    overrides: customers(emptyPageJson),
    builder: (_) =>
        const AppShell(location: '/musteriler', child: CustomersScreen()),
  );

  List<Override> card(
    Map<String, Object?> customer,
    Map<String, Object?> history, {
    bool withPackage = true,
    Map<String, Object?> sessionJson = ownerSessionJson,
    Map<String, Object?>? packagesJson,
  }) => [
    ...base(sessionJson: sessionJson),
    customerProvider.overrideWith(
      (ref, id) => CustomerSummary.fromJson(customer),
    ),
    customerAppointmentsProvider.overrideWith(
      (ref, id) =>
          ManageListCustomerAppointments200Response.fromJson(history).items,
    ),
    customerPackagesProvider.overrideWith(
      (ref, id) => packagesJson != null
          ? CustomerPackagePage.fromJson(packagesJson).items
          : withPackage
          ? CustomerPackagePage.fromJson(fonPackagePageJson()).items
          : const <CustomerPackage>[],
    ),
    customerLoyaltyCardProvider.overrideWith(
      (ref, id) => CustomerLoyaltyCard.fromJson(
        withPackage
            ? loyaltyCardJson(stamps: 7)
            : {'program': null, 'stampCount': 0, 'rewards': <Object?>[]},
      ),
    ),
  ];

  screenGoldenTest(
    'Müşteri kartı',
    fileName: 'musteri_karti',
    overrides: card(selinJson(), customerAppointmentsJson()),
    builder: (_) => const CustomerCardScreen(customerId: selinId),
  );

  screenGoldenTest(
    'Müşteri kartı paketler',
    fileName: 'musteri_karti_paketler',
    overrides: card(
      selinJson(),
      customerAppointmentsJson(),
      withPackage: false,
      packagesJson: customerPackagesTabJson(),
    ),
    builder: (_) => const CustomerCardScreen(
      customerId: selinId,
      initialTab: CustomerTab.packages,
    ),
  );

  screenGoldenTest(
    'Müşteri kartı ödemeler',
    fileName: 'musteri_karti_odemeler',
    overrides: [
      // Sadakat kartı yok: sekme içeriği ilk ekranda.
      ...card(selinJson(), customerAppointmentsJson(), withPackage: false),
      customerPaymentsProvider.overrideWith(
        (ref, id) => CustomerPaymentPage.fromJson(customerPaymentsJson()).items,
      ),
    ],
    builder: (_) => const CustomerCardScreen(
      customerId: selinId,
      initialTab: CustomerTab.payments,
    ),
  );

  screenGoldenTest(
    'Müşteri kartı değerlendirmeler',
    fileName: 'musteri_karti_degerlendirmeler',
    overrides: [
      // Sadakat kartı yok: sekme içeriği ilk ekranda.
      ...card(selinJson(), customerAppointmentsJson(), withPackage: false),
      customerReviewsProvider.overrideWith(
        (ref, id) => CustomerReviewPage.fromJson(customerReviewsJson()).items,
      ),
    ],
    builder: (_) => const CustomerCardScreen(
      customerId: selinId,
      initialTab: CustomerTab.reviews,
    ),
  );

  screenGoldenTest(
    'Müşteri kartı yeni',
    fileName: 'musteri_karti_yeni',
    // Oturumdaki personelin (Can) randevusu: alt satır "Saç kesimi · sizinle".
    overrides: card(
      denizJson(),
      denizAppointmentsJson(),
      withPackage: false,
      sessionJson: staffSessionJson,
    ),
    builder: (_) => const CustomerCardScreen(customerId: denizId),
  );

  List<Override> notifications({bool empty = false}) => [
    ...base(unread: empty ? 0 : 3),
    notificationsProvider.overrideWith(
      (ref, unreadOnly) =>
          InAppNotificationPage.fromJson(notificationsJson(empty: empty)),
    ),
  ];

  screenGoldenTest(
    'Bildirimler',
    fileName: 'bildirimler',
    overrides: notifications(),
    builder: (_) =>
        const AppShell(location: '/bildirimler', child: NotificationsScreen()),
  );

  screenGoldenTest(
    'Bildirimler boş',
    fileName: 'bildirimler_bos',
    overrides: notifications(empty: true),
    builder: (_) =>
        const AppShell(location: '/bildirimler', child: NotificationsScreen()),
  );

  screenGoldenTest(
    'Profil',
    fileName: 'profil',
    overrides: [
      ...base(),
      myCommissionProvider.overrideWith(
        (ref) => MyCommissionSummary.fromJson(commissionJson()),
      ),
      myProfileProvider.overrideWith(
        (ref) => MyProfile.fromJson(myProfileJson(title: 'Kuaför')),
      ),
    ],
    builder: (_) => const AppShell(location: '/profil', child: ProfileScreen()),
  );

  screenGoldenTest(
    'Primim',
    fileName: 'primim',
    overrides: [
      ...base(),
      myCommissionProvider.overrideWith(
        (ref) => MyCommissionSummary.fromJson(commissionJson()),
      ),
    ],
    builder: (_) => const CommissionScreen(),
  );

  screenGoldenTest(
    'İşletme bilgileri',
    fileName: 'isletme_bilgileri',
    overrides: [
      ...base(),
      businessInfoProvider.overrideWith(
        (ref) => (
          brand: Brand.fromJson(brandJson()),
          branch: Branch.fromJson(branchJson()),
        ),
      ),
    ],
    builder: (_) => const BusinessInfoScreen(),
  );

  screenGoldenTest(
    'Çalışma saatleri',
    fileName: 'calisma_saatleri',
    overrides: [
      ...base(),
      hoursProvider.overrideWith(
        (ref) => (
          branch: Branch.fromJson(branchJson()),
          hours: WeeklyHours.fromJson(weeklyHoursJson()),
          overrides: [
            for (final o in overridesJson()['items']! as List)
              WorkingHoursOverride.fromJson(o as Map<String, Object?>),
          ],
        ),
      ),
    ],
    builder: (_) => const WorkingHoursScreen(),
  );

  screenGoldenTest(
    'Özel gün ekle',
    fileName: 'ozel_gun_ekle',
    overrides: base(),
    builder: (context) {
      final r = context.omvilaRenkler;
      return ColoredBox(
        color: r.ustKatman,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: r.zeminYukseltilmis,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(OmvilaKose.koseXl),
              ),
            ),
            child: const SheetBody(
              child: SpecialDaySheet(branchId: branchId, today: '2027-01-01'),
            ),
          ),
        ),
      );
    },
  );

  ServicesData services({
    bool empty = false,
    List<Object?> inactive = const [],
  }) => (
    branchName: 'Kadıköy',
    services: empty
        ? const <Service>[]
        : [
            for (final j in catalogServicesJson()['items']! as List)
              Service.fromJson(j as Map<String, Object?>),
          ],
    inactive: [
      for (final j in inactive) Service.fromJson(j! as Map<String, Object?>),
    ],
    categories: [
      for (final j in categoriesJson()['items']! as List)
        ServiceCategory.fromJson(j as Map<String, Object?>),
    ],
  );

  screenGoldenTest(
    'Hizmetler',
    fileName: 'hizmetler',
    overrides: [
      ...base(),
      catalogServicesProvider.overrideWith((ref) => services()),
    ],
    builder: (_) => const ServicesScreen(),
  );

  screenGoldenTest(
    'Pasif hizmetler',
    fileName: 'hizmetler_pasif',
    overrides: [
      ...base(),
      catalogServicesProvider.overrideWith(
        (ref) => services(inactive: inactiveServicesJson()),
      ),
    ],
    builder: (_) => const ServicesScreen(),
    prepare: (tester) async {
      await tester.pumpAndSettle();
      final chips = find.text('Pasif · 2');
      for (var i = 0; i < chips.evaluate().length; i++) {
        await tester.tap(chips.at(i));
      }

      await tester.pumpAndSettle();
    },
  );

  screenGoldenTest(
    'Hizmeti pasifleştir onayı',
    fileName: 'hizmet_pasif',
    overrides: base(),
    builder: (context) => ColoredBox(
      color: context.omvilaRenkler.ustKatman,
      child: const DeactivateServiceDialog(serviceName: 'Balyaj'),
    ),
  );

  screenGoldenTest(
    'Hizmet kullanımda',
    fileName: 'hizmet_pasif_engel',
    overrides: base(),
    builder: (context) => ColoredBox(
      color: context.omvilaRenkler.ustKatman,
      child: const ServiceInUseDialog(
        serviceName: 'Fön',
        rows: [
          ('Satıştaki paket', 'Fön paketi'),
          ('Kalan paket seansı', '7 seans · 3 müşteri'),
          ('Sadakat kartı hediyesi', 'Fön'),
        ],
      ),
    ),
  );

  screenGoldenTest(
    'Hizmetler boş',
    fileName: 'hizmetler_bos',
    overrides: [
      ...base(),
      catalogServicesProvider.overrideWith((ref) => services(empty: true)),
      brandIndustryProvider.overrideWith((ref) => IndustryCode.hairSalon),
    ],
    builder: (_) => const ServicesScreen(),
  );

  screenGoldenTest(
    'Hazır liste',
    fileName: 'hizmet_sablon',
    overrides: [
      ...base(),
      templatesProvider.overrideWith(
        (ref) => (
          industry: IndustryCode.hairSalon,
          items: [
            for (final j in templatesJson()['items']! as List)
              ServiceTemplate.fromJson(j as Map<String, Object?>),
          ],
        ),
      ),
    ],
    builder: (_) => const ServiceTemplatesScreen(),
  );

  final balyaj = Service.fromJson({
    ...(catalogServicesJson()['items']! as List)[3] as Map<String, Object?>,
    'durationMinutes': 120,
    'description': 'Uzunluğa göre değişir, prova dahil',
    'staffIds': [defneId, zeynepId],
    'stages': [
      {'name': 'Uygulama', 'durationMinutes': 45, 'staffBusy': true},
      {'name': 'Bekleme', 'durationMinutes': 40, 'staffBusy': false},
      {'name': 'Yıkama ve fön', 'durationMinutes': 35, 'staffBusy': true},
    ],
  });

  screenGoldenTest(
    'Hizmeti düzenle',
    fileName: 'hizmet_ekle',
    overrides: [
      ...base(),
      serviceFormProvider(balyaj.id).overrideWith(
        (ref) => (
          branchId: branchId,
          branchName: 'Kadıköy',
          categories: services().categories,
          staff: [
            for (final j in staffJson()['items']! as List)
              StaffSummary.fromJson(j as Map<String, Object?>),
          ],
          depositAvailable: true,
          transferWindowMinutes: 120,
          resolved: balyaj,
          base: balyaj,
        ),
      ),
    ],
    builder: (_) => ServiceEditScreen(serviceId: balyaj.id),
  );

  screenGoldenTest(
    'Aşama ekle',
    fileName: 'asama_ekle',
    overrides: base(),
    builder: (context) {
      final r = context.omvilaRenkler;
      return ColoredBox(
        color: r.ustKatman,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: r.zeminYukseltilmis,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(OmvilaKose.koseXl),
              ),
            ),
            child: SheetBody(
              child: StageSheet(
                initial: ServiceStage(
                  name: 'Bekleme',
                  durationMinutes: 40,
                  staffBusy: false,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  screenGoldenTest(
    'Kategori ekle',
    fileName: 'kategori_ekle',
    overrides: base(),
    builder: (context) {
      final r = context.omvilaRenkler;
      return ColoredBox(
        color: r.ustKatman,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: r.zeminYukseltilmis,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(OmvilaKose.koseXl),
              ),
            ),
            child: const SheetBody(child: CategorySheet()),
          ),
        ),
      );
    },
  );

  Widget sheet(BuildContext context, Widget child) {
    final r = context.omvilaRenkler;
    return ColoredBox(
      color: r.ustKatman,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: r.zeminYukseltilmis,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(OmvilaKose.koseXl),
            ),
          ),
          child: SheetBody(child: child),
        ),
      ),
    );
  }

  List<StaffSummary> team({bool onlyOwner = false}) => [
    for (final j in teamJson(onlyOwner: onlyOwner)['items']! as List)
      StaffSummary.fromJson(j as Map<String, Object?>),
  ];

  screenGoldenTest(
    'Personel',
    fileName: 'personel',
    overrides: [
      ...base(),
      staffListProvider.overrideWith(
        (ref) => (
          branchId: branchId,
          branchName: 'Kadıköy',
          staff: team(),
          stats: {
            teamIds.owner: (weekAppointments: 38, occupancyPercent: 86),
            teamIds.mert: (weekAppointments: 31, occupancyPercent: 72),
            teamIds.zeynep: (weekAppointments: 27, occupancyPercent: 68),
            teamIds.can: (weekAppointments: 9, occupancyPercent: 30),
          },
        ),
      ),
    ],
    builder: (_) => const StaffScreen(),
  );

  screenGoldenTest(
    'Personel boş',
    fileName: 'personel_bos',
    overrides: [
      ...base(),
      staffListProvider.overrideWith(
        (ref) => (
          branchId: branchId,
          branchName: 'Kadıköy',
          staff: team(onlyOwner: true),
          stats: const <String, StaffStats>{},
        ),
      ),
      onboardingProvider.overrideWith(
        (ref) => OnboardingChecklist.fromJson({
          'completedCount': 3,
          'totalCount': 5,
          'steps': [
            for (final (i, key) in const [
              'BusinessCreated',
              'WorkingHours',
              'Services',
              'Staff',
              'ShareBookingLink',
            ].indexed)
              {'key': key, 'done': i < 3},
          ],
        }),
      ),
    ],
    builder: (_) => const StaffScreen(),
  );

  screenGoldenTest(
    'Personel ekle',
    fileName: 'personel_ekle',
    overrides: [
      ...base(),
      staffFormProvider.overrideWith(
        (ref) => (
          branchId: branchId,
          branchName: 'Kadıköy',
          services: services().services,
          colorsInUse: {'#14857A', '#D85E40', '#9C8566', '#2F6BB8'},
        ),
      ),
    ],
    builder: (_) => const StaffNewScreen(),
  );

  screenGoldenTest(
    'Personel hizmet ayarı',
    fileName: 'personel_hizmet_ayar',
    overrides: base(),
    builder: (context) => sheet(
      context,
      StaffServiceSheet(
        service: Service.fromJson(
          (catalogServicesJson()['items']! as List)[3] as Map<String, Object?>,
        ),
        personName: 'Deniz Kara',
        initial: (durationMinutes: 210, surchargeMinor: 30000),
      ),
    ),
  );

  screenGoldenTest(
    'Personel prim',
    fileName: 'personel_prim',
    overrides: base(),
    builder: (context) => sheet(
      context,
      const CommissionSheet(
        personName: 'Deniz Kara',
        initial: (service: 22, sale: 10),
      ),
    ),
  );

  final mert = StaffDetail.fromJson(mertDetailJson(phone: '+905382741905'));
  StaffDetailData mertData() => (
    branchId: branchId,
    branchName: 'Kadıköy',
    today: '2026-11-25',
    staff: mert,
    stats: (weekAppointments: 31, occupancyPercent: 72),
    timeOff: [
      for (final j in mertTimeOffJson()['items']! as List)
        TimeOff.fromJson(j as Map<String, Object?>),
    ],
    services: services().services,
  );
  List<Override> mertOverrides() => [
    ...base(),
    staffDetailProvider(teamIds.mert).overrideWith((ref) => mertData()),
  ];

  final rules = BrandSettings.fromJson(brandSettingsJson());

  screenGoldenTest(
    'Rezervasyon sayfası',
    fileName: 'rezervasyon_sayfasi',
    overrides: [
      ...base(),
      bookingPageProvider.overrideWith(
        (ref) => BookingPageSettings.fromJson(bookingPageJson),
      ),
      galleryBrandProvider.overrideWith(
        (ref) => Brand.fromJson(brandJson(gallery: 5)),
      ),
    ],
    builder: (_) => const BookingPageScreen(),
  );

  screenGoldenTest(
    'Galeri fotoğrafı',
    fileName: 'rezervasyon_galeri_foto',
    overrides: base(),
    builder: (context) => sheet(
      context,
      const PhotoSheet(
        url: 'https://img.test/gallery/2.jpg',
        index: 1,
        count: 5,
      ),
    ),
  );

  screenGoldenTest(
    'Randevu kuralları',
    fileName: 'randevu_kurallari',
    overrides: [...base(), brandSettingsProvider.overrideWith((ref) => rules)],
    builder: (_) => const BookingRulesScreen(),
  );

  screenGoldenTest(
    'Kapora ve IBAN',
    fileName: 'kapora_iban',
    overrides: [
      ...base(),
      depositDataProvider.overrideWith(
        (ref) =>
            (account: BankAccount.fromJson(bankAccountJson()), settings: rules),
      ),
    ],
    builder: (_) => const DepositAccountScreen(),
  );

  screenGoldenTest(
    'Personel detayı',
    fileName: 'personel_detay',
    overrides: mertOverrides(),
    builder: (_) => StaffDetailScreen(staffId: teamIds.mert),
  );

  screenGoldenTest(
    'Personel saatleri',
    fileName: 'personel_saatleri',
    overrides: mertOverrides(),
    builder: (_) => StaffHoursScreen(staffId: teamIds.mert),
  );

  screenGoldenTest(
    'Personel hizmetleri',
    fileName: 'personel_hizmetler',
    overrides: mertOverrides(),
    builder: (_) => StaffServicesScreen(staffId: teamIds.mert),
  );

  screenGoldenTest(
    'Personel rol',
    fileName: 'personel_rol',
    overrides: base(),
    builder: (context) => sheet(
      context,
      const RoleSheet(
        staffName: 'Mert Demir',
        initial: StaffUpdateRoleEnum.staff,
      ),
    ),
  );

  screenGoldenTest(
    'Personel unvan',
    fileName: 'personel_unvan',
    overrides: base(),
    builder: (context) => sheet(
      context,
      const TitleSheet(staffName: 'Mert Demir', initial: 'Berber'),
    ),
  );

  screenGoldenTest(
    'Personel bilgi',
    fileName: 'personel_bilgi',
    overrides: base(),
    builder: (context) => sheet(context, StaffInfoSheet(staff: mert)),
  );

  screenGoldenTest(
    'Personel pasifleştir',
    fileName: 'personel_pasif',
    overrides: base(),
    builder: (context) => ColoredBox(
      color: context.omvilaRenkler.ustKatman,
      child: const DeactivateDialog(staffName: 'Mert Demir'),
    ),
  );

  List<Override> timeOffOverrides() => [
    ...base(),
    affectedAppointmentsProvider.overrideWith(
      (ref, q) => [
        for (final j in mertCalendarJson()['appointments']! as List)
          CalendarAppointment.fromJson(j as Map<String, Object?>),
      ],
    ),
  ];

  screenGoldenTest(
    'İzin ekle',
    fileName: 'izin_ekle',
    overrides: timeOffOverrides(),
    builder: (context) => sheet(
      context,
      TimeOffSheet(
        branchId: branchId,
        staffId: teamIds.mert,
        staffName: 'Mert Demir',
        today: '2026-11-25',
      ),
    ),
  );

  screenGoldenTest(
    'İzin ekle saatli',
    fileName: 'izin_ekle_saatli',
    overrides: timeOffOverrides(),
    builder: (context) => sheet(
      context,
      TimeOffSheet(
        branchId: branchId,
        staffId: teamIds.mert,
        staffName: 'Mert Demir',
        today: '2026-11-25',
        initial: TimeOffDraft(today: '2026-11-25')
          ..allDay = false
          ..start = '13:00'
          ..end = '16:00'
          ..type = TimeOffCreateTypeEnum.training,
      ),
    ),
  );

  screenGoldenTest(
    'Profilim',
    fileName: 'profilim',
    overrides: [
      ...base(),
      myProfileProvider.overrideWith(
        (ref) => MyProfile.fromJson(
          myProfileJson(canEditTitle: false, title: 'Kuaför'),
        ),
      ),
    ],
    builder: (_) => const MyProfileScreen(),
  );

  // Kırpma sayfaları (FotografKirp, LogoKirp): fotoğraf çerçeveyi doldurur
  // ve yuvarlak önizlenir; geniş logo sığdırılır, boş alan dama deseni.
  screenGoldenTest(
    'Fotoğrafı kırpın',
    fileName: 'fotograf_kirp',
    overrides: base(),
    builder: (_) => ImageCropScreen(
      image: sampleImage(1200, 900),
      target: CropTarget.photo,
      fileName: 'IMG_0001.jpg',
    ),
  );

  screenGoldenTest(
    'Logoyu kırpın',
    fileName: 'logo_kirp',
    overrides: base(),
    builder: (_) => ImageCropScreen(
      image: sampleImage(1600, 400),
      target: CropTarget.logo,
      fileName: 'logo.png',
    ),
  );

  // QR kartı ve hikâye görseli (bildirim-dagitim/QrKart, Hikaye): paylaşılan
  // PNG'nin çizimi, ekrana sığdırılmış. Hikâyede amblem varlıktan yüklenir;
  // burada amblemsiz.
  screenGoldenTest(
    'QR kartı görseli',
    fileName: 'qr_karti_gorseli',
    overrides: base(),
    builder: (_) => const _Drawing(size: qrCardSize, story: false),
  );

  screenGoldenTest(
    'Hikâye görseli',
    fileName: 'hikaye_gorseli',
    overrides: base(),
    builder: (_) => const _Drawing(size: storySize, story: true),
  );

  // GaleriKirp: galeri fotoğrafı 4:3 çerçeveyi doldurur.
  screenGoldenTest(
    'Galeri fotoğrafını kırpın',
    fileName: 'galeri_kirp',
    overrides: base(),
    builder: (_) => ImageCropScreen(
      image: sampleImage(1600, 1000),
      target: CropTarget.gallery,
      fileName: 'IMG_0002.jpg',
    ),
  );

  screenGoldenTest(
    'Ayarlar',
    fileName: 'ayarlar',
    overrides: [
      ...base(),
      keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
      privacyNoticeUrlProvider.overrideWithValue(
        Uri.parse('https://omvila.com.tr/yasal/kvkk/'),
      ),
    ],
    builder: (_) => const SettingsScreen(),
  );

  // Logo varken "Logoyu değiştir" ve "Kaldır" (T-159 (4)). Test ortamında
  // ağ yok: karo baş harflere düşer.
  screenGoldenTest(
    'Ayarlar (logo var)',
    fileName: 'ayarlar_logo',
    overrides: [
      ...base(
        sessionJson: {
          ...ownerSessionJson,
          'brand': {
            ...ownerSessionJson['brand']! as Map<String, Object?>,
            'logoUrl': 'https://img.test/brand-logos/l.png',
          },
        },
      ),
      keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
      privacyNoticeUrlProvider.overrideWithValue(
        Uri.parse('https://omvila.com.tr/yasal/kvkk/'),
      ),
    ],
    builder: (_) => const SettingsScreen(),
  );

  screenGoldenTest(
    'Bildirim ayarları',
    fileName: 'bildirim_ayar',
    overrides: [
      ...base(),
      myPreferencesProvider.overrideWith(
        (ref) => MyNotificationPreferences.fromJson(preferencesJson()),
      ),
    ],
    builder: (_) => const NotificationSettingsScreen(),
  );
}

/// Paylaşım görselinin çizimi (golden için ekrana sığdırılır).
class _Drawing extends StatelessWidget {
  const new({required this.size, required this.story});

  final Size size;
  final bool story;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.omvilaRenkler.zemin,
    child: Center(
      child: FittedBox(
        child: SizedBox.fromSize(
          size: size,
          child: CustomPaint(painter: _DrawingPainter(story: story)),
        ),
      ),
    ),
  );
}

class _DrawingPainter extends CustomPainter {
  const new({required this.story});

  final bool story;

  @override
  void paint(Canvas canvas, Size size) => story
      ? drawStoryImage(
          canvas,
          url: 'https://omvila.com/kuafor-defne',
          brand: 'Kuaför Defne',
          branch: 'Moda',
        )
      : drawQrCard(
          canvas,
          url: 'https://omvila.com/kuafor-defne',
          brand: 'Kuaför Defne',
        );

  @override
  bool shouldRepaint(_DrawingPainter old) => old.story != story;
}

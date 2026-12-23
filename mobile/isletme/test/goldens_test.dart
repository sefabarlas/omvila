import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/app_update/app_update_controller.dart';
import 'package:omvila_isletme/features/app_update/app_update_view.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_isletme/features/appointments/presentation/actions_sheet.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_detail_screen.dart';
import 'package:omvila_isletme/features/appointments/presentation/checkout_sheet.dart';
import 'package:omvila_isletme/features/appointments/presentation/deposit_refund_sheet.dart';
import 'package:omvila_isletme/features/appointments/presentation/deposit_sheet.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/auth/presentation/login_code_screen.dart';
import 'package:omvila_isletme/features/auth/presentation/login_screen.dart';
import 'package:omvila_isletme/features/auth/presentation/signup_screen.dart';
import 'package:omvila_isletme/features/auth/presentation/splash_screen.dart';
import 'package:omvila_isletme/features/calendar/data/calendar_repository.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart';
import 'package:omvila_isletme/features/cash/data/cash_repository.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_close_sheet.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_screen.dart';
import 'package:omvila_isletme/features/customers/data/customer_repository.dart';
import 'package:omvila_isletme/features/customers/presentation/customer_packages_tab.dart';
import 'package:omvila_isletme/features/customers/presentation/customer_sms_sheet.dart';
import 'package:omvila_isletme/features/customers/presentation/loyalty_card.dart';
import 'package:omvila_isletme/features/gift_vouchers/data/gift_voucher_repository.dart';
import 'package:omvila_isletme/features/gift_vouchers/presentation/gift_voucher_sell_screen.dart';
import 'package:omvila_isletme/features/gift_vouchers/presentation/gift_vouchers_screen.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/new_appointment/presentation/new_appointment_screen.dart';
import 'package:omvila_isletme/features/notifications/data/notification_repository.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';
import 'package:omvila_isletme/features/packages/presentation/package_edit_screen.dart';
import 'package:omvila_isletme/features/packages/presentation/package_sell_screen.dart';
import 'package:omvila_isletme/features/packages/presentation/packages_screen.dart';
import 'package:omvila_isletme/features/push/data/push_prompt_controller.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';
import 'package:omvila_isletme/features/push/presentation/notification_permission_screen.dart';
import 'package:omvila_isletme/features/reviews/data/review_repository.dart';
import 'package:omvila_isletme/features/reviews/presentation/review_reply_sheet.dart';
import 'package:omvila_isletme/features/reviews/presentation/reviews_screen.dart';
import 'package:omvila_isletme/features/shell/presentation/app_shell.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_isletme/features/today/data/owner_today_repository.dart';
import 'package:omvila_isletme/features/today/data/today_repository.dart';
import 'package:omvila_isletme/features/today/presentation/today_screen.dart';
import 'package:omvila_isletme/features/waitlist/data/waitlist_repository.dart';
import 'package:omvila_isletme/features/waitlist/presentation/waitlist_add_sheet.dart';
import 'package:omvila_isletme/features/waitlist/presentation/waitlist_offer_sheet.dart';
import 'package:omvila_isletme/features/waitlist/presentation/waitlist_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import 'helpers/appointment_fixtures.dart';
import 'helpers/cash_fixtures.dart';
import 'helpers/fixtures.dart';
import 'helpers/gift_voucher_fixtures.dart';
import 'helpers/hints.dart';
import 'helpers/owner_fixtures.dart';
import 'helpers/package_fixtures.dart';
import 'helpers/review_fixtures.dart';
import 'helpers/screen_fixtures.dart';
import 'helpers/screen_golden.dart';
import 'helpers/waitlist_fixtures.dart';

// Kural: dilim-05 KK11, dilim-10 KK1-KK2 (Kayit, MainKurulum) — ana ekranlar açık/koyu ve 1.3× yazı ölçeğinde
// golden (design/ekranlar/isletme-uygulamasi/ ile karşılaştırma için).
void main() {
  final clock = FixedClock.parse('2026-11-25T09:10:00Z');

  List<Override> todayOverrides(
    Map<String, Object?> json, {
    PushPermission permission = PushPermission.granted,
    Map<String, Object?> sessionJson = ownerSessionJson,
    OwnerToday? owner,
  }) => [
    clockProvider.overrideWithValue(clock),
    authControllerProvider.overrideWith(() => FixedAuth(session(sessionJson))),
    // Sekme çubuğundaki okunmamış rozeti (tasarımda 3).
    unreadNotificationCountProvider.overrideWith((ref) => 3),
    pushPromptProvider.overrideWith(
      () => FixedPushPrompt(permission: permission),
    ),
    todayProvider.overrideWith(
      (ref) => TodaySnapshot(today: today(json), fetchedAt: clock.now()),
    ),
    bookingUrlProvider.overrideWith((ref) => bookingPageJson['url']! as String),
    ownerTodayProvider.overrideWith((ref) => owner),
  ];

  screenGoldenTest(
    'Açılış',
    fileName: 'acilis',
    overrides: [authControllerProvider.overrideWith(() => FixedAuth(null))],
    builder: (_) => const SplashScreen(),
  );

  screenGoldenTest(
    'Giriş',
    fileName: 'giris',
    builder: (_) => const LoginScreen(),
  );

  screenGoldenTest(
    'Kayıt',
    fileName: 'kayit',
    builder: (_) => const SignupScreen(),
  );

  screenGoldenTest(
    'Giriş kodu',
    fileName: 'giris_kod',
    builder: (_) => LoginCodeScreen(
      step: OtpStep(
        phoneE164: '+905324187705',
        challenge: OtpChallengeResponse.fromJson(otpChallengeJson),
      ),
    ),
  );

  screenGoldenTest(
    'Bildirim izni',
    fileName: 'bildirim_izni',
    builder: (_) => const NotificationPermissionScreen(),
  );

  screenGoldenTest(
    'Bugün',
    fileName: 'bugun',
    overrides: todayOverrides(todayJson()),
    builder: (_) => const AppShell(location: '/bugun', child: TodayScreen()),
  );

  // T-183: MainGuncellemeVar ve GuncellemeZorunlu (iOS metni, tasarım gibi).
  screenGoldenTest(
    'Bugün: yeni sürüm şeridi',
    fileName: 'bugun_guncelleme_var',
    overrides: [
      ...todayOverrides(todayJson()),
      appUpdateProvider.overrideWith(
        () => FixedAppUpdate(
          const AppUpdateState(
            installed: '1.0.0',
            need: UpdateNeed.recommended,
            minimum: '1.0.0',
            recommended: '1.1.0',
          ),
        ),
      ),
    ],
    builder: (_) => const AppShell(location: '/bugun', child: TodayScreen()),
  );

  screenGoldenTest(
    'Güncelleme zorunlu',
    fileName: 'guncelleme_zorunlu',
    overrides: [
      appPlatformProvider.overrideWithValue(DevicePlatform.iOS),
      appUpdateProvider.overrideWith(
        () => FixedAppUpdate(
          const AppUpdateState(
            installed: '1.0.0',
            need: UpdateNeed.required,
            minimum: '1.1.0',
            recommended: '1.1.0',
          ),
        ),
      ),
    ],
    builder: (_) => const AppUpdateBoundary(child: SizedBox.shrink()),
  );

  screenGoldenTest(
    'Bugün (sahip)',
    fileName: 'bugun_sahip',
    overrides: todayOverrides(
      todayJson(),
      owner: (
        overview: ManageOverview.fromJson(ownerOverviewJson()),
        queue: PendingApprovalList.fromJson(approvalQueueJson()),
        rebook: ManageListRebookDueCustomers200Response.fromJson(
          rebookDueJson(),
        ),
        fetchedAt: clock.now(),
      ),
    ),
    builder: (_) => const AppShell(location: '/bugun', child: TodayScreen()),
  );

  screenGoldenTest(
    'Bugün kurulum',
    fileName: 'bugun_kurulum',
    overrides: [
      ...todayOverrides(
        emptyTodayJson(),
        sessionJson: {
          ...ownerSessionJson,
          'brand': {
            ...ownerSessionJson['brand']! as Map<String, Object?>,
            'status': 'Onboarding',
          },
          'subscription': {'status': 'Trialing', 'trialEndsOn': '2026-12-09'},
        },
      ),
      onboardingProvider.overrideWith(
        (ref) => OnboardingChecklist.fromJson({
          'completedCount': 1,
          'totalCount': 5,
          'steps': [
            {'key': 'BusinessCreated', 'done': true},
            for (final key in ['WorkingHours', 'Services', 'Staff'])
              {'key': key, 'done': false},
            {'key': 'ShareBookingLink', 'done': false},
          ],
        }),
      ),
      brandIndustryProvider.overrideWith((ref) => IndustryCode.hairSalon),
    ],
    builder: (_) => const AppShell(location: '/bugun', child: TodayScreen()),
  );

  screenGoldenTest(
    'Bugün boş',
    fileName: 'bugun_bos',
    overrides: todayOverrides(emptyTodayJson()),
    builder: (_) => const AppShell(location: '/bugun', child: TodayScreen()),
  );

  screenGoldenTest(
    'Bugün bildirim kapalı',
    fileName: 'bugun_bildirim_kapali',
    overrides: todayOverrides(todayJson(), permission: PushPermission.denied),
    builder: (_) => const AppShell(location: '/bugun', child: TodayScreen()),
  );

  screenGoldenTest(
    'Bugün salt okunur',
    fileName: 'bugun_salt_okunur',
    overrides: todayOverrides(
      todayJson(),
      sessionJson: {
        ...ownerSessionJson,
        'subscription': {'status': 'ReadOnly'},
      },
    ),
    builder: (_) => const AppShell(location: '/bugun', child: TodayScreen()),
  );

  List<Override> base({
    Map<String, Object?> sessionJson = ownerSessionJson,
  }) => [
    clockProvider.overrideWithValue(clock),
    authControllerProvider.overrideWith(() => FixedAuth(session(sessionJson))),
    unreadNotificationCountProvider.overrideWith((ref) => 3),
  ];

  List<Override> calendarOverrides(Map<String, Object?> json) => [
    ...base(),
    calendarProvider.overrideWith((ref, range) => CalendarView.fromJson(json)),
  ];

  screenGoldenTest(
    'Takvim',
    fileName: 'takvim',
    overrides: calendarOverrides(calendarJson()),
    builder: (_) =>
        const AppShell(location: '/takvim', child: CalendarScreen()),
  );

  screenGoldenTest(
    'Takvim: ipucu',
    fileName: 'takvim_ipucu',
    overrides: [...calendarOverrides(calendarJson()), noHintsSeen],
    builder: (_) =>
        const AppShell(location: '/takvim', child: CalendarScreen()),
  );

  screenGoldenTest(
    'Takvim boş',
    fileName: 'takvim_bos',
    overrides: calendarOverrides(calendarJson(empty: true)),
    builder: (_) =>
        const AppShell(location: '/takvim', child: CalendarScreen()),
  );

  // Bugün (25 Kasım) kapalı gün.
  Map<String, Object?> closeToday(Map<String, Object?> day) =>
      day['date'] != '2026-11-25'
      ? day
      : {
          ...day,
          'isClosed': true,
          'closureNote': 'Haftalık kapalı gün.',
          'branchIntervals': <Object>[],
        };
  final closedJson = calendarJson();
  closedJson['days'] = (closedJson['days']! as List<Map<String, Object?>>)
      .map(closeToday)
      .toList();
  screenGoldenTest(
    'Takvim kapalı',
    fileName: 'takvim_kapali',
    overrides: calendarOverrides(closedJson),
    builder: (_) =>
        const AppShell(location: '/takvim', child: CalendarScreen()),
  );

  List<Override> detailOverrides(Map<String, Object?> json) => [
    ...base(),
    appointmentProvider.overrideWith(
      (ref, id) => AppointmentDetail.fromJson(json),
    ),
    customerPackagesProvider.overrideWith(
      (ref, id) => CustomerPackagePage.fromJson(fonPackagePageJson()).items,
    ),
  ];

  screenGoldenTest(
    'Randevu ayrıntısı',
    fileName: 'randevu_detay',
    overrides: detailOverrides(checkedInJson()),
    builder: (_) => const AppointmentDetailScreen(appointmentId: checkedInId),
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

  screenGoldenTest(
    'Randevu işlemleri',
    fileName: 'randevu_islem',
    overrides: base(),
    builder: (context) => sheet(
      context,
      ActionsSheet(
        appointment: AppointmentDetail.fromJson(checkedInJson()),
        // Tasarımdaki seçenekler (RandevuIslem); "Gelmedi işaretini geri
        // al" yalnız NoShow randevuda görünür (T-109 (5)).
        actions: const [AppointmentAction.reschedule, AppointmentAction.cancel],
      ),
    ),
  );

  screenGoldenTest(
    'Ödeme al',
    fileName: 'odeme_al',
    overrides: detailOverrides(checkedInJson()),
    builder: (context) => sheet(
      context,
      CheckoutSheet(appointment: AppointmentDetail.fromJson(checkedInJson())),
    ),
  );

  screenGoldenTest(
    'Ödeme al: ipucu',
    fileName: 'odeme_al_ipucu',
    overrides: [...detailOverrides(checkedInJson()), noHintsSeen],
    builder: (context) => sheet(
      context,
      CheckoutSheet(appointment: AppointmentDetail.fromJson(checkedInJson())),
    ),
  );

  screenGoldenTest(
    'Ödeme al: hediye çeki',
    fileName: 'odeme_al_hediye_ceki',
    overrides: detailOverrides(checkedInJson()),
    builder: (context) => sheet(
      context,
      CheckoutSheet(
        appointment: AppointmentDetail.fromJson(checkedInJson()),
        initialVoucher: GiftVoucherSummary.fromJson(
          voucherJson(
            id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd002',
            code: 'R8TD-3HWN',
            amountMinor: 150000,
            expiresOn: '2027-11-18',
          ),
        ),
      ),
    ),
  );

  screenGoldenTest(
    'Ödeme al: sadakat hediyesi',
    fileName: 'odeme_al_hediye',
    overrides: [
      ...base(),
      appointmentProvider.overrideWith(
        (ref, id) => AppointmentDetail.fromJson(checkedInJson()),
      ),
      customerPackagesProvider.overrideWith((ref, id) => const []),
      customerLoyaltyCardProvider.overrideWith(
        (ref, id) => CustomerLoyaltyCard.fromJson(loyaltyCardJson()),
      ),
    ],
    builder: (context) => sheet(
      context,
      CheckoutSheet(
        appointment: AppointmentDetail.fromJson(checkedInJson()),
        startWithGift: true,
      ),
    ),
  );

  CustomerPackage tabPackage() =>
      CustomerPackagePage.fromJson(customerPackagesTabJson()).items.first;

  screenGoldenTest(
    'Seans geri ver',
    fileName: 'paket_seans_geri_ver',
    overrides: base(),
    builder: (context) {
      final p = tabPackage();
      return sheet(
        context,
        RestoreSessionSheet(package: p, usages: burnedSessions(p)),
      );
    },
  );

  screenGoldenTest(
    'Paketi devret',
    fileName: 'paket_devret',
    overrides: base(),
    builder: (context) => sheet(
      context,
      TransferPackageSheet(
        package: tabPackage(),
        initialTo: CustomerSummary.fromJson(denizJson()),
      ),
    ),
  );

  screenGoldenTest(
    'SMS gönder',
    fileName: 'musteri_sms',
    overrides: [
      ...base(),
      customerSmsOptionsProvider.overrideWith(
        (ref, id) => CustomerSmsOptions.fromJson(customerSmsOptionsJson()),
      ),
    ],
    builder: (context) => sheet(
      context,
      CustomerSmsSheet(customer: CustomerSummary.fromJson(selinJson())),
    ),
  );

  screenGoldenTest(
    'Damgayı düzelt',
    fileName: 'sadakat_duzelt',
    overrides: base(),
    builder: (context) {
      final card = CustomerLoyaltyCard.fromJson(loyaltyCardJson(stamps: 7));
      return sheet(
        context,
        LoyaltyAdjustSheet(
          customerId: customerId,
          card: card,
          program: card.program!,
        ),
      );
    },
  );

  screenGoldenTest(
    'Kapora onayı',
    fileName: 'kapora_onay',
    overrides: base(),
    builder: (context) => sheet(
      context,
      DepositSheet(
        appointment: AppointmentDetail.fromJson(unreachedDepositJson()),
      ),
    ),
  );

  screenGoldenTest(
    'Kapora onayı: ipucu',
    fileName: 'kapora_onay_ipucu',
    overrides: [...base(), noHintsSeen],
    builder: (context) => sheet(
      context,
      DepositSheet(
        appointment: AppointmentDetail.fromJson(unreachedDepositJson()),
      ),
    ),
  );

  screenGoldenTest(
    'Randevu ayrıntısı: kapora iadesi',
    fileName: 'randevu_detay_iade',
    overrides: detailOverrides(cancelledDepositJson()),
    builder: (_) => const AppointmentDetailScreen(appointmentId: depositId),
  );

  screenGoldenTest(
    'Salon iade etti',
    fileName: 'kapora_iade',
    overrides: base(),
    builder: (context) => sheet(
      context,
      DepositRefundSheet(
        appointment: AppointmentDetail.fromJson(cancelledDepositJson()),
      ),
    ),
  );

  List<Override> cashOverrides(Map<String, Object?> json) => [
    ...base(),
    cashDayProvider.overrideWith((ref, key) => CashDay.fromJson(json)),
  ];

  screenGoldenTest(
    'Kasa',
    fileName: 'kasa',
    overrides: cashOverrides(cashDayJson()),
    builder: (_) => const CashScreen(),
  );

  screenGoldenTest(
    'Kasa boş',
    fileName: 'kasa_bos',
    overrides: cashOverrides(emptyCashDayJson()),
    builder: (_) => const CashScreen(),
  );

  screenGoldenTest(
    'Günü kapat',
    fileName: 'gun_kapat',
    overrides: base(),
    builder: (context) => sheet(
      context,
      CashCloseSheet(
        day: CashDay.fromJson(cashDayJson()),
        dayKey: (
          branchId: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
          date: '2026-11-25',
        ),
      ),
    ),
  );

  List<Override> waitlistOverrides(Map<String, Object?> json) => [
    ...base(),
    waitlistProvider.overrideWith((ref, id) => WaitlistList.fromJson(json)),
  ];

  screenGoldenTest(
    'Bekleme listesi',
    fileName: 'bekleme',
    overrides: waitlistOverrides(waitlistJson()),
    builder: (_) => const WaitlistScreen(),
  );

  screenGoldenTest(
    'Bekleme listesi: ipucu',
    fileName: 'bekleme_ipucu',
    overrides: [...waitlistOverrides(waitlistJson()), noHintsSeen],
    builder: (_) => const WaitlistScreen(),
  );

  screenGoldenTest(
    'Bekleme listesi boş',
    fileName: 'bekleme_bos',
    overrides: waitlistOverrides(waitlistJson(empty: true)),
    builder: (_) => const WaitlistScreen(),
  );

  screenGoldenTest(
    'Listeye ekle',
    fileName: 'bekleme_ekle',
    overrides: [
      ...base(),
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
    ],
    builder: (context) => sheet(
      context,
      WaitlistAddSheet(
        branchId: branchId,
        customer: CustomerSummary.fromJson(
          (customersJson()['items']! as List).single! as Map<String, dynamic>,
        ),
      ),
    ),
  );

  screenGoldenTest(
    'Listeye ekle · yeni müşteri',
    fileName: 'bekleme_ekle_yeni',
    overrides: [
      ...base(),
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
    ],
    builder: (context) => sheet(
      context,
      const WaitlistAddSheet(
        branchId: branchId,
        draft: (fullName: 'Seda Aksoy', phone: '0532 901 44 18'),
      ),
    ),
  );

  screenGoldenTest(
    'Saat öner',
    fileName: 'bekleme_saat_oner',
    overrides: base(),
    builder: (context) => sheet(
      context,
      WaitlistOfferSheet(
        entry: WaitlistEntryView.fromJson(
          (waitlistJson()['items']! as List).last! as Map<String, dynamic>,
        ),
        timeZone: 'Europe/Istanbul',
        holdMinutes: 15,
        now: DateTime.utc(2026, 11, 25, 9, 4),
        slots: [
          for (final d in ['2026-11-26', '2026-11-27', '2026-11-28'])
            SlotSearchResult.fromJson(waitlistSlotsJson(d)).slots.single,
        ],
      ),
    ),
  );

  screenGoldenTest(
    'Paketler',
    fileName: 'paketler',
    overrides: [
      ...base(),
      packagesProvider.overrideWith(
        (ref, b) => PackageList.fromJson(packageListJson()),
      ),
    ],
    builder: (_) => const PackagesScreen(),
  );

  screenGoldenTest(
    'Paketler boş',
    fileName: 'paketler_bos',
    overrides: [
      ...base(),
      packagesProvider.overrideWith(
        (ref, b) => PackageList.fromJson(packageListJson(items: const [])),
      ),
    ],
    builder: (_) => const PackagesScreen(),
  );

  screenGoldenTest(
    'Paket oluştur',
    fileName: 'paket_olustur',
    overrides: base(),
    builder: (_) => PackageEditScreen(
      template: PackageDefinition.fromJson({
        ...packageJson(name: 'Manikür · 6 seans', priceMinor: 170000),
        'items': [
          {'serviceId': fonId, 'serviceName': 'Manikür', 'sessionCount': 6},
          {
            'serviceId': kesimId,
            'serviceName': 'Kalıcı oje',
            'sessionCount': 2,
          },
        ],
        'saleCommissionPercent': 10,
      }),
    ),
  );

  screenGoldenTest(
    'Müşteriye paket sat',
    fileName: 'paket_sat',
    overrides: [
      ...base(sessionJson: staffSessionJson),
      staffProvider.overrideWith(
        (ref, b) => [
          for (final s in staffJson()['items']! as List)
            StaffSummary.fromJson(s as Map<String, Object?>),
        ],
      ),
    ],
    builder: (_) => PackageSellScreen(
      branchId: branchId,
      customer: CustomerSummary.fromJson(
        (customersJson()['items']! as List).first as Map<String, Object?>,
      ),
      initialPackage: PackageDefinition.fromJson({
        ...packageJson(name: 'Manikür · 6 seans', priceMinor: 170000),
        'items': [
          {'serviceId': fonId, 'serviceName': 'Manikür', 'sessionCount': 6},
        ],
      }),
    ),
  );

  screenGoldenTest(
    'Hediye çekleri',
    fileName: 'hediye_cekleri',
    overrides: [
      ...base(),
      giftVouchersProvider.overrideWith(
        (ref, q) => GiftVoucherPage.fromJson(voucherPageJson()),
      ),
    ],
    builder: (_) => const GiftVouchersScreen(),
  );

  screenGoldenTest(
    'Hediye çeki sat',
    fileName: 'hediye_ceki_sat',
    overrides: base(),
    builder: (_) => GiftVoucherSellScreen(
      branch: BranchRef(id: branchId, name: 'Kadıköy'),
      initialAmount: '1.000',
    ),
  );

  screenGoldenTest(
    'Değerlendirmeler',
    fileName: 'degerlendirmeler',
    overrides: [
      ...base(),
      reviewsProvider.overrideWith(
        (ref, q) => ReviewPage.fromJson(reviewPageJson()),
      ),
    ],
    builder: (_) => const ReviewsScreen(),
  );

  screenGoldenTest(
    'Değerlendirmeyi yanıtla',
    fileName: 'degerlendirme_yanit',
    overrides: base(),
    builder: (context) => sheet(
      context,
      ReviewReplySheet(review: ReviewView.fromJson(reviewJson())),
    ),
  );

  screenGoldenTest(
    'Yeni randevu',
    fileName: 'yeni_randevu',
    overrides: [
      ...base(),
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
    ],
    builder: (_) => const NewAppointmentScreen(initialDate: '2026-11-26'),
  );
}

/// Sabit sürüm durumu; denetim yapmaz.
class FixedAppUpdate extends AppUpdateController {
  /// [fixed] durumu.
  new(this.fixed);

  /// Durum.
  final AppUpdateState fixed;

  @override
  AppUpdateState build() => fixed;

  @override
  Future<void> check() async {}
}

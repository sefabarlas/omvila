import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/notifications/data/notification_repository.dart';
import 'package:omvila_isletme/features/owner/data/billing_repository.dart';
import 'package:omvila_isletme/features/owner/data/loyalty_repository.dart';
import 'package:omvila_isletme/features/owner/data/owner_settings_repository.dart';
import 'package:omvila_isletme/features/owner/data/reports_repository.dart';
import 'package:omvila_isletme/features/owner/data/subscription_repository.dart';
import 'package:omvila_isletme/features/owner/presentation/credit_sheets.dart';
import 'package:omvila_isletme/features/owner/presentation/customer_notifications_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/loyalty_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/panel_sheet.dart';
import 'package:omvila_isletme/features/owner/presentation/reports_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/sms_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/staff_permissions_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/subscription_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/transfer_widgets.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import 'helpers/fixtures.dart';
import 'helpers/owner_fixtures.dart';
import 'helpers/screen_fixtures.dart';
import 'helpers/screen_golden.dart';

// Kural: dilim-10 Parça 3 — Sadakat, PanelGerekli, PersonelYetkileri,
// BildirimAyarlariMarka, Kontor, KontorAl, KontorAlHavale, GonderenAdi,
// HavaleBildir, Abonelik açık/koyu ve 1.3× yazı
// ölçeğinde golden (design/ekranlar/isletme-uygulamasi/ ile karşılaştırma).
void main() {
  final clock = FixedClock.parse('2026-11-25T09:10:00Z');

  List<Override> base() => [
    clockProvider.overrideWithValue(clock),
    authControllerProvider.overrideWith(
      () => FixedAuth(session(ownerSessionJson)),
    ),
    unreadNotificationCountProvider.overrideWith((ref) => 3),
  ];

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
    'Sadakat kartı',
    fileName: 'sadakat',
    overrides: [
      ...base(),
      loyaltyProgramProvider.overrideWith(
        (ref) => LoyaltyProgram.fromJson(loyaltyProgramJson()),
      ),
      catalogServicesProvider.overrideWith(
        (ref) => (
          branchName: 'Kadıköy',
          services: [
            for (final j in catalogServicesJson()['items']! as List)
              Service.fromJson(j as Map<String, Object?>),
          ],
          categories: const <ServiceCategory>[],
        ),
      ),
    ],
    builder: (_) => const LoyaltyScreen(),
  );

  screenGoldenTest(
    'Salon panelinden yapılır',
    fileName: 'panel_gerekli',
    overrides: base(),
    builder: (context) => sheet(context, const PanelSheet()),
  );

  screenGoldenTest(
    'Personele ek yetkiler',
    fileName: 'personel_yetkileri',
    overrides: [
      ...base(),
      staffPermissionSettingsProvider.overrideWith(
        (ref) => StaffPermissionSettings.fromJson(staffPermissionsJson()),
      ),
    ],
    builder: (_) => const StaffPermissionsScreen(),
  );

  screenGoldenTest(
    'Müşteri bildirimleri',
    fileName: 'bildirim_ayarlari_marka',
    overrides: [
      ...base(),
      notificationSettingsProvider.overrideWith(
        (ref) => NotificationSettings.fromJson(notificationSettingsJson()),
      ),
    ],
    builder: (_) => const CustomerNotificationsScreen(),
  );

  screenGoldenTest(
    'SMS ve kontör',
    fileName: 'kontor',
    overrides: [
      ...base(),
      smsOverviewProvider.overrideWith(
        (ref) => SmsOverview.fromJson(smsOverviewJson()),
      ),
    ],
    builder: (_) => const SmsScreen(),
  );

  screenGoldenTest(
    'Kontör al',
    fileName: 'kontor_al',
    overrides: [
      ...base(),
      creditPackagesProvider.overrideWith(
        (ref) => [
          for (final j in creditPackagesJson()['items']! as List)
            CreditPackage.fromJson(j as Map<String, Object?>),
        ],
      ),
    ],
    builder: (context) => sheet(context, const CreditSheet()),
  );

  screenGoldenTest(
    'Kontör al: havale bilgisi',
    fileName: 'kontor_al_havale',
    overrides: base(),
    builder: (context) => sheet(
      context,
      CreditSheet(
        initial: CreditPurchaseInstructions.fromJson(creditInstructionsJson()),
      ),
    ),
  );

  screenGoldenTest(
    'Gönderen adı başvurusu',
    fileName: 'gonderen_adi',
    overrides: base(),
    builder: (context) => sheet(context, const SenderSheet()),
  );

  screenGoldenTest(
    'Havaleyi bildir',
    fileName: 'havale_bildir',
    overrides: base(),
    builder: (context) => sheet(
      context,
      const TransferNoticeSheet(purpose: PaymentNoticePurpose.subscription),
    ),
  );

  screenGoldenTest(
    'Abonelik ve fatura',
    fileName: 'abonelik',
    overrides: [
      ...base(),
      subscriptionProvider.overrideWith(
        (ref) => (
          detail: SubscriptionDetail.fromJson(subscriptionJson()),
          invoices: [
            for (final j in invoicesJson()['items']! as List)
              SubscriptionInvoice.fromJson(j as Map<String, Object?>),
          ],
        ),
      ),
    ],
    builder: (_) => const SubscriptionScreen(),
  );

  ReportData report({required bool empty}) => (
    branchName: 'Kadıköy',
    overview: ReportOverview.fromJson(reportOverviewJson(empty: empty)),
    commissions: CommissionReport.fromJson(commissionReportJson()),
  );

  for (final (name, empty) in [('raporlar', false), ('raporlar_bos', true)]) {
    screenGoldenTest(
      'Raporlar ve prim ($name)',
      fileName: name,
      overrides: [
        ...base(),
        reportProvider.overrideWith((ref, _) => report(empty: empty)),
      ],
      builder: (_) => const ReportsScreen(),
    );
  }
}

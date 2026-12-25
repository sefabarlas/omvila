import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_detail_screen.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/auth/presentation/login_code_screen.dart';
import 'package:omvila_isletme/features/auth/presentation/login_screen.dart';
import 'package:omvila_isletme/features/auth/presentation/signup_screen.dart';
import 'package:omvila_isletme/features/auth/presentation/splash_intro.dart';
import 'package:omvila_isletme/features/auth/presentation/splash_screen.dart';
import 'package:omvila_isletme/features/branches/presentation/branch_new_screen.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_screen.dart';
import 'package:omvila_isletme/features/customers/presentation/customer_card_screen.dart';
import 'package:omvila_isletme/features/customers/presentation/customers_screen.dart';
import 'package:omvila_isletme/features/gift_vouchers/presentation/gift_vouchers_screen.dart';
import 'package:omvila_isletme/features/new_appointment/presentation/new_appointment_screen.dart';
import 'package:omvila_isletme/features/new_appointment/presentation/reschedule_screen.dart';
import 'package:omvila_isletme/features/notifications/presentation/notifications_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/customer_notifications_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/loyalty_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/reports_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/sms_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/staff_permissions_screen.dart';
import 'package:omvila_isletme/features/owner/presentation/subscription_screen.dart';
import 'package:omvila_isletme/features/packages/presentation/packages_screen.dart';
import 'package:omvila_isletme/features/products/presentation/products_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/account_deletion_screens.dart';
import 'package:omvila_isletme/features/profile/presentation/commission_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/my_profile_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/notification_settings_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/profile_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/settings_screen.dart';
import 'package:omvila_isletme/features/push/data/push_prompt_controller.dart';
import 'package:omvila_isletme/features/push/presentation/notification_permission_screen.dart';
import 'package:omvila_isletme/features/reviews/presentation/reviews_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/booking_page_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/booking_rules_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/business_info_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/deposit_account_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/service_edit_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/service_templates_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/services_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_detail_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_hours_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_new_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_services_screen.dart';
import 'package:omvila_isletme/features/setup/presentation/working_hours_screen.dart';
import 'package:omvila_isletme/features/shell/presentation/app_shell.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/suspension/data/suspension_repository.dart';
import 'package:omvila_isletme/features/suspension/presentation/brand_suspended_screen.dart';
import 'package:omvila_isletme/features/today/presentation/today_screen.dart';
import 'package:omvila_isletme/features/waitlist/presentation/waitlist_screen.dart';
import 'package:omvila_isletme/features/walk_ins/presentation/walk_in_screen.dart';

/// Oturum ve izin durumuna göre yönlendirme. Bildirimden randevu
/// ayrıntısına derin bağlantı `Routes.appointment`.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(authControllerProvider, (_, _) => refresh.value++)
    ..listen(pushPromptProvider, (_, _) => refresh.value++)
    ..listen(splashIntroProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      location: state.matchedLocation,
      auth: ref.read(authControllerProvider),
      prompt: ref.read(pushPromptProvider),
      splashIntroDone: ref.read(splashIntroProvider),
    ),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.login,
        builder: (_, _) => const LoginScreen(),
        routes: [
          GoRoute(
            path: 'kayit',
            builder: (_, state) => SignupScreen(
              verified: state.extra is VerifiedPhone
                  ? state.extra! as VerifiedPhone
                  : null,
            ),
          ),
          GoRoute(
            path: 'kod',
            builder: (_, state) =>
                LoginCodeScreen(step: state.extra! as OtpStep),
            redirect: (_, state) =>
                state.extra is OtpStep ? null : Routes.login,
          ),
        ],
      ),
      GoRoute(
        path: Routes.notificationPermission,
        builder: (_, _) => const NotificationPermissionScreen(),
      ),
      ShellRoute(
        builder: (_, state, child) =>
            AppShell(location: state.matchedLocation, child: child),
        // Sekmeler arası geçişte hareket yok (mobil/README.md § Hareket); iOS'ta
        // varsayılan sayfa geçişi yeni sekmeyi eskisinin üstüne kaydırır.
        routes: [
          _tab(Routes.today, (_) => const TodayScreen()),
          _tab(Routes.calendar, (_) => const CalendarScreen()),
          _tab(Routes.customers, (state) {
            final rebook = state.uri.queryParameters['liste'] == 'tekrar';
            return CustomersScreen(
              key: ValueKey(rebook),
              initialRebook: rebook,
            );
          }),
          _tab(Routes.walkIns, (_) => const WalkInScreen()),
          _tab(Routes.notifications, (_) => const NotificationsScreen()),
          _tab(Routes.profile, (_) => const ProfileScreen()),
        ],
      ),
      GoRoute(
        path: Routes.newAppointment,
        builder: (_, state) => NewAppointmentScreen(
          initialDate: _localDate(state.uri.queryParameters['gun']),
          initialCustomer: state.extra is CustomerSummary
              ? state.extra! as CustomerSummary
              : null,
        ),
      ),
      GoRoute(
        path: '/musteriler/:id',
        builder: (_, state) =>
            CustomerCardScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: Routes.businessInfo,
        builder: (_, _) => const BusinessInfoScreen(),
      ),
      GoRoute(
        path: Routes.branchNew,
        builder: (_, _) => const BranchNewScreen(),
      ),
      GoRoute(
        path: Routes.workingHours,
        builder: (_, _) => const WorkingHoursScreen(),
      ),
      GoRoute(path: Routes.cash, builder: (_, _) => const CashScreen()),
      GoRoute(path: Routes.reviews, builder: (_, _) => const ReviewsScreen()),
      GoRoute(path: Routes.packages, builder: (_, _) => const PackagesScreen()),
      GoRoute(
        path: Routes.giftVouchers,
        builder: (_, _) => const GiftVouchersScreen(),
      ),
      GoRoute(path: Routes.products, builder: (_, _) => const ProductsScreen()),
      GoRoute(path: Routes.waitlist, builder: (_, _) => const WaitlistScreen()),
      GoRoute(path: Routes.services, builder: (_, _) => const ServicesScreen()),
      GoRoute(path: Routes.staff, builder: (_, _) => const StaffScreen()),
      GoRoute(path: Routes.staffNew, builder: (_, _) => const StaffNewScreen()),
      GoRoute(
        path: Routes.bookingPage,
        builder: (_, _) => const BookingPageScreen(),
      ),
      GoRoute(
        path: Routes.depositAccount,
        builder: (_, _) => const DepositAccountScreen(),
      ),
      GoRoute(
        path: Routes.bookingRules,
        builder: (_, _) => const BookingRulesScreen(),
      ),
      GoRoute(path: Routes.loyalty, builder: (_, _) => const LoyaltyScreen()),
      GoRoute(path: Routes.sms, builder: (_, _) => const SmsScreen()),
      GoRoute(path: Routes.reports, builder: (_, _) => const ReportsScreen()),
      GoRoute(
        path: Routes.subscription,
        builder: (_, _) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: Routes.staffPermissions,
        builder: (_, _) => const StaffPermissionsScreen(),
      ),
      GoRoute(
        path: Routes.customerNotifications,
        builder: (_, _) => const CustomerNotificationsScreen(),
      ),
      GoRoute(
        path: Routes.staffDetailPattern,
        builder: (_, state) =>
            StaffDetailScreen(staffId: state.pathParameters['staffId']!),
      ),
      GoRoute(
        path: Routes.staffHoursPattern,
        builder: (_, state) =>
            StaffHoursScreen(staffId: state.pathParameters['staffId']!),
      ),
      GoRoute(
        path: Routes.staffServicesPattern,
        builder: (_, state) =>
            StaffServicesScreen(staffId: state.pathParameters['staffId']!),
      ),
      GoRoute(
        path: Routes.serviceTemplates,
        builder: (_, _) => const ServiceTemplatesScreen(),
      ),
      GoRoute(
        path: Routes.serviceNew,
        builder: (_, _) => const ServiceEditScreen(),
      ),
      GoRoute(
        path: Routes.serviceEditPattern,
        builder: (_, state) =>
            ServiceEditScreen(serviceId: state.pathParameters['serviceId']),
      ),
      GoRoute(
        path: Routes.commission,
        builder: (_, _) => const CommissionScreen(),
      ),
      GoRoute(
        path: Routes.myProfile,
        builder: (_, _) => const MyProfileScreen(),
      ),
      GoRoute(
        path: Routes.accountDeletion,
        builder: (_, _) => const AccountDeletionScreen(),
      ),
      GoRoute(
        path: Routes.accountDeletionCode,
        builder: (_, state) =>
            AccountDeletionCodeScreen(step: state.extra! as DeletionCodeStep),
      ),
      GoRoute(
        path: Routes.suspended,
        builder: (_, _) => const BrandSuspendedScreen(),
      ),
      GoRoute(
        path: Routes.accountDeleted,
        builder: (_, state) => AccountDeletedScreen(
          brandName: state.extra is String ? state.extra! as String : '',
        ),
      ),
      GoRoute(
        path: Routes.notificationSettings,
        builder: (_, _) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: '/randevu/:id',
        builder: (_, state) =>
            AppointmentDetailScreen(appointmentId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'degistir',
            builder: (_, state) =>
                RescheduleScreen(appointmentId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Yönlendirme kuralı (saf işlev; testte doğrudan denenir).
@visibleForTesting
String? redirectFor({
  required String location,
  required AsyncValue<ManageSession?> auth,
  required AsyncValue<PushPromptState> prompt,
  bool splashIntroDone = true,
}) {
  // Açılışın giriş hareketi bitmeden açılıştan çıkılmaz.
  if (location == Routes.splash && !splashIntroDone) {
    return null;
  }
  // HesapSilindi oturum silinirken ve silindikten sonra açık kalır.
  if (location == Routes.accountDeleted) {
    return null;
  }

  final promptState = prompt.value;
  if (!auth.hasValue || promptState == null) {
    // Açılış: oturum okunuyor veya bağlantı hatası (Açılış "Tekrar dene").
    return location == Routes.splash ? null : Routes.splash;
  }

  final session = auth.value;
  final onLogin = location.startsWith(Routes.login);
  if (session == null) {
    return onLogin ? null : Routes.login;
  }

  // Marka askıda: hangi ekran istenirse istensin HesapAskida; yalnız hesap
  // silme (sahipte kapatma talebi) açılır (dilim-13).
  if (session.isSuspended) {
    const open = {
      Routes.suspended,
      Routes.accountDeletion,
      Routes.accountDeletionCode,
    };
    return open.contains(location) ? null : Routes.suspended;
  }

  if (onLogin || location == Routes.splash || location == Routes.suspended) {
    return promptState.asked ? Routes.today : Routes.notificationPermission;
  }

  const tabRoots = [
    Routes.calendar,
    Routes.customers,
    Routes.walkIns,
    Routes.notifications,
  ];
  final allowed = {
    for (final tab in tabsFor(session)) tab.path,
    if (session.can('walkin.manage')) Routes.walkIns,
  };
  if (tabRoots.contains(location) && !allowed.contains(location)) {
    return Routes.today;
  }

  if (location.startsWith('${Routes.customers}/') &&
      !session.can('customer.view')) {
    return Routes.today;
  }

  if (location == Routes.newAppointment && !session.can('appointment.create')) {
    return Routes.today;
  }

  return null;
}

/// Sorgudaki gün yalnız "yyyy-aa-gg" ise kullanılır.
String? _localDate(String? value) =>
    value != null && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)
    ? value
    : null;

/// Alt sekme sayfası: geçişsiz.
GoRoute _tab(String path, Widget Function(GoRouterState state) screen) =>
    GoRoute(
      path: path,
      pageBuilder: (_, state) =>
          NoTransitionPage(key: state.pageKey, child: screen(state)),
    );

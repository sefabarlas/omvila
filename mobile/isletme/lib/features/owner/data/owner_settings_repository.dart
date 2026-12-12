import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Personele ek yetkiler (PersonelYetkileri; settings.roles).
final FutureProvider<StaffPermissionSettings> staffPermissionSettingsProvider =
    FutureProvider.autoDispose<StaffPermissionSettings>(
      (ref) => _call(
        ref
            .watch(apiProvider)
            .getManageBrandApi()
            .manageGetStaffPermissionSettings,
      ),
    );

/// Müşteri bildirimleri (BildirimAyarlariMarka; settings.manage).
final FutureProvider<NotificationSettings> notificationSettingsProvider =
    FutureProvider.autoDispose<NotificationSettings>(
      (ref) => _call(
        ref
            .watch(apiProvider)
            .getManageNotificationsApi()
            .manageGetNotificationSettings,
      ),
    );

/// Sözleşmedeki hatırlatma sınırı: en fazla 3 zaman.
const maxReminders = 3;

/// "Ekle" seçenekleri (panelle aynı); kayıtlı değer listede yoksa çipte
/// yine adıyla görünür.
const reminderChoices = [4320, 2880, 1440, 240, 180, 120, 60, 30];

/// 1440 → "1 gün önce", 120 → "2 saat önce", 90 → "90 dk önce".
String reminderLabel(int minutes) => minutes % 1440 == 0
    ? '${minutes ~/ 1440} gün önce'
    : minutes % 60 == 0
    ? '${minutes ~/ 60} saat önce'
    : '$minutes dk önce';

/// Şablon satırının adı (panelle aynı; eventCode + variant).
String templateName(NotificationTemplateSetting t) {
  final base = switch (t.eventCode) {
    CustomerNotificationEvent.appointmentPeriodConfirmed => 'Randevu onaylandı',
    CustomerNotificationEvent.appointmentPeriodRequested => 'Talep alındı',
    CustomerNotificationEvent.appointmentPeriodApproved => 'Talep onaylandı',
    CustomerNotificationEvent.appointmentPeriodApprovalExpired =>
      'Talep zamanında yanıtlanmadı',
    CustomerNotificationEvent.appointmentPeriodDeclined => 'Talep onaylanmadı',
    CustomerNotificationEvent.appointmentPeriodReminder => 'Hatırlatma',
    CustomerNotificationEvent.appointmentPeriodRescheduled => 'Saat değişti',
    CustomerNotificationEvent.appointmentPeriodCancelledBySalon =>
      'Salon iptal etti',
    CustomerNotificationEvent.waitlistPeriodOffer => 'Bekleme listesi teklifi',
    CustomerNotificationEvent.walkinPeriodAlmostTurn => 'Sırası yaklaştı',
    CustomerNotificationEvent.reviewPeriodInvite => 'Değerlendirme daveti',
    _ => 'Bildirim',
  };
  final variant = t.variant;
  return variant == null
      ? base
      : '$base (${variant == 'same_day' ? 'aynı gün' : variant})';
}

/// Sahip ayarlarının kaydı (If-Match).
class OwnerSettingsActions {
  /// Eylemler.
  new(this._ref);

  final Ref _ref;

  /// Personele ek yetkileri kaydeder.
  Future<StaffPermissionSettings> savePermissions(
    String version, {
    required bool cancelOwn,
    required bool markDeposit,
  }) async {
    final saved = await _call(
      () => _ref
          .read(apiProvider)
          .getManageBrandApi()
          .manageUpdateStaffPermissionSettings(
            ifMatch: ifMatch(version),
            staffPermissionSettingsUpdate: StaffPermissionSettingsUpdate(
              staffCanCancelOwnAppointments: cancelOwn,
              staffCanMarkDeposit: markDeposit,
            ),
          ),
    );
    _ref.invalidate(staffPermissionSettingsProvider);
    return saved;
  }

  /// Müşteri bildirimlerini kaydeder; şablonlar gönderilmez (değişmez).
  Future<NotificationSettings> saveNotifications(
    String version, {
    required List<int> reminders,
    required bool reviewInvite,
    required bool weeklySummary,
  }) async {
    final saved = await _call(
      () => _ref
          .read(apiProvider)
          .getManageNotificationsApi()
          .manageUpdateNotificationSettings(
            ifMatch: ifMatch(version),
            notificationSettingsUpdate: NotificationSettingsUpdate(
              reminderOffsetsMinutes: reminders.toSet(),
              reviewInviteEnabled: reviewInvite,
              weeklySummaryEmailEnabled: weeklySummary,
            ),
          ),
    );
    _ref.invalidate(notificationSettingsProvider);
    return saved;
  }
}

/// Kayıt eylemleri.
final Provider<OwnerSettingsActions> ownerSettingsActionsProvider =
    Provider<OwnerSettingsActions>(OwnerSettingsActions.new);

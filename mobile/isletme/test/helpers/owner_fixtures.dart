/// Dilim 10 Parça 3 (işletme sahibinin işleri) sahte verileri.
library;

/// Fön (catalogServicesJson ikinci hizmet).
const fonServiceId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8102';

/// Saç kesimi (catalogServicesJson ilk hizmet).
const kesimServiceId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8101';

/// Sadakat kartı kuralı (manageGetLoyaltyProgram).
Map<String, Object?> loyaltyProgramJson({bool configured = true}) => {
  'configured': configured,
  'isEnabled': configured,
  'stampTarget': 10,
  'stampTargetMin': 2,
  'stampTargetMax': 50,
  'rewardService': configured ? {'id': fonServiceId, 'name': 'Fön'} : null,
  'eligibleScope': 'AllServices',
  'eligibleServiceIds': <String>[],
  'rewardValidityDays': null,
  'version': configured ? 'W/"7"' : 'W/"0"',
};

/// Personele ek yetkiler (manageGetStaffPermissionSettings).
Map<String, Object?> staffPermissionsJson() => {
  'staffCanCancelOwnAppointments': false,
  'staffCanMarkDeposit': true,
  'version': 'W/"3"',
};

Map<String, Object?> _template(
  String event,
  String body, {
  String? custom,
  String? variant,
}) => {
  'eventCode': event,
  'variant': variant,
  'channel': 'Sms',
  'systemBody': body,
  'customBody': custom,
  'variables': ['ad', 'tarih', 'saat', 'salon'],
  'requiredVariables': <String>[],
  'maxLength': 150,
};

/// Müşteri bildirimleri (manageGetNotificationSettings).
Map<String, Object?> notificationSettingsJson() => {
  'reminderOffsetsMinutes': [1440, 120],
  'reviewInviteEnabled': true,
  'weeklySummaryEmailEnabled': true,
  'templates': [
    _template(
      'appointment.confirmed',
      '{salon}: {tarih} {saat} randevunuz onaylandı.',
      custom:
          'Merhaba {ad}, {tarih} {saat} randevunuz onaylandı. Görüşmek '
          'üzere.',
    ),
    _template(
      'appointment.reminder',
      "Hatırlatma: Yarın {saat}'da {salon}'te randevunuz var.",
    ),
    _template(
      'waitlist.offer',
      '{salon}: Beklediğiniz {tarih} {saat} boşaldı. Onaylamak için '
          'bağlantıya dokunun.',
    ),
  ],
  'version': 'W/"9"',
};

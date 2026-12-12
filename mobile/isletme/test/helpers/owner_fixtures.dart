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

/// Orta paket.
const ortaPackageId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f9a02';

/// SMS ve kontör (manageGetSmsOverview).
Map<String, Object?> smsOverviewJson({String status = 'Approved'}) => {
  'creditBalance': 1240,
  'estimatedDaysLeft': 18,
  'lowCreditThreshold': 200,
  'isLow': false,
  'sentThisMonth': {
    'month': '2026-11-01',
    'smsCount': 862,
    'creditsUsed': 862,
    'notificationCount': 1904,
  },
  'sender': {
    'name': 'KUAFORALYA',
    'status': status,
    'effectiveName': status == 'Approved' ? 'KUAFORALYA' : 'OMVILA',
    'submittedUtc': '2026-11-02T08:00:00Z',
    'decidedUtc': null,
    'rejectionReason': null,
  },
};

/// Kontör paketleri; fiyat S-14'e kadar tanımsız.
Map<String, Object?> creditPackagesJson() => {
  'items': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f9a01',
      'code': 'small',
      'name': 'Başlangıç',
      'credits': 1000,
      'price': null,
    },
    {
      'id': ortaPackageId,
      'code': 'medium',
      'name': 'Orta',
      'credits': 5000,
      'price': null,
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f9a03',
      'code': 'large',
      'name': 'Büyük',
      'credits': 20000,
      'price': null,
    },
  ],
};

/// Kontör havale bilgisi; OMVILA hesabı ve fiyat tanımsız (S-14).
Map<String, Object?> creditInstructionsJson() => {
  'creditPackageId': ortaPackageId,
  'credits': 5000,
  'amount': null,
  'transferCode': 'KNT-KD-1125',
  'omvilaBankAccount': null,
};

/// Havale bildirimi yanıtı (manageNotifyTransfer).
Map<String, Object?> paymentNoticeJson({String purpose = 'Credits'}) => {
  'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f9b01',
  'purpose': purpose,
  'transferCode': purpose == 'Credits' ? 'KNT-KD-1125' : 'ABN-KD-1125',
  'expectedAmount': null,
  'credits': purpose == 'Credits' ? 5000 : null,
  'senderName': 'Defne Kaya',
  'hasReceipt': false,
  'status': 'Pending',
  'notifiedUtc': '2026-11-25T09:10:00Z',
};

/// Fatura kimliği.
const invoiceId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f9c01';

/// Abonelik (manageGetSubscription): deneme, 9 gün kaldı; OMVILA hesabı
/// tanımlı, fiyat tanımsız (S-14).
Map<String, Object?> subscriptionJson({bool pending = false}) => {
  'status': 'Trialing',
  'plan': {'code': 'salon', 'name': 'Salon'},
  'billingCycle': 'Monthly',
  'paymentMethod': null,
  'trialEndsOn': '2026-12-04',
  'currentPeriodStart': '2026-11-20',
  'currentPeriodEnd': '2026-12-04',
  'pastDueSince': null,
  'readOnlyOn': null,
  'readOnlySince': null,
  'branches': {'count': 2, 'included': 1, 'extra': 1},
  'staff': {'count': 5, 'limit': null},
  'amountDue': null,
  'transferCode': 'ABN-KD-1125',
  'omvilaBankAccount': {
    'accountHolderName': 'OMVILA',
    'bankName': null,
    'iban': 'TR330006100519786457841326',
  },
  'pendingNotice': pending ? paymentNoticeJson(purpose: 'Subscription') : null,
};

/// Faturalar (manageListInvoices).
Map<String, Object?> invoicesJson() => {
  'items': [
    {
      'id': invoiceId,
      'invoiceNumber': 'OMV-2026-000184',
      'periodStart': '2026-10-01',
      'periodEnd': '2026-10-31',
      'amount': {'amountMinor': 100000, 'currency': 'TRY'},
      'tax': {'amountMinor': 20000, 'currency': 'TRY'},
      'total': {'amountMinor': 120000, 'currency': 'TRY'},
      'status': 'Paid',
      'issuedUtc': '2026-10-01T06:00:00Z',
      'paidUtc': '2026-10-03T09:00:00Z',
      'paidVia': 'BankTransfer',
    },
  ],
  'nextCursor': null,
};

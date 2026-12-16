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
    'smsCount': 0,
    'whatsAppCount': 862,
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

/// Raporlar özeti (manageGetReportOverview): 23–25 Kasım; boşsa hepsi 0.
Map<String, Object?> reportOverviewJson({bool empty = false}) {
  Map<String, Object?> try_(int minor) => {
    'amountMinor': minor,
    'currency': 'TRY',
  };
  return {
    'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
    'timeZone': 'Europe/Istanbul',
    'from': '2026-11-23',
    'to': '2026-11-25',
    'earnedRevenue': try_(empty ? 0 : 6120000),
    'completedAppointmentCount': empty ? 0 : 118,
    'earnedRevenueChangePercent': empty ? null : 9.2,
    'collections': try_(empty ? 0 : 6795000),
    'noShow': {
      'count': empty ? 0 : 5,
      'percent': empty ? null : 4,
      'lostRevenue': try_(empty ? 0 : 215000),
    },
    'online': {
      'appointmentCount': empty ? 0 : 54,
      'percent': empty ? null : 46,
    },
    'dailyCollections': [
      for (final (day, minor, closed) in [
        ('2026-11-23', 0, true),
        ('2026-11-24', 1120000, false),
        ('2026-11-25', 980000, false),
      ])
        {'date': day, 'amountMinor': empty ? 0 : minor, 'isClosed': closed},
    ],
    'currency': 'TRY',
  };
}

/// Personel ve prim (manageGetCommissionReport).
Map<String, Object?> commissionReportJson() => {
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'from': '2026-11-23',
  'to': '2026-11-25',
  'currency': 'TRY',
  'totalCommissionMinor': 934100,
  'items': [
    for (final (name, count, revenue, percent, total) in [
      ('Defne Kaya', 38, 2430000, 24, 583200),
      ('Mert Demir', 31, 1595000, 22, 350900),
    ])
      {
        'staffId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7$count',
        'staffName': name,
        'appointmentCount': count,
        'serviceRevenueMinor': revenue,
        'serviceCommissionPercent': percent,
        'serviceCommissionMinor': total,
        'saleCommissionMinor': 0,
        'totalCommissionMinor': total,
      },
  ],
};

/// Sahip özeti (manageGetOverview): ciro, onay, sıra, doluluk, bir gelmedi.
Map<String, Object?> ownerOverviewJson() => {
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'branchName': 'Kadıköy',
  'timeZone': 'Europe/Istanbul',
  'date': '2026-11-25',
  'generatedUtc': '2026-11-25T09:10:00Z',
  'todayRevenue': {'amountMinor': 984000, 'currency': 'TRY'},
  'todayAppointmentCount': 16,
  'pendingApproval': {
    'count': 3,
    'earliestHoldExpiresUtc': '2026-11-25T10:45:00Z',
  },
  'walkIns': {'waitingCount': 3, 'estimatedWaitMinutesForNew': 35},
  'weeklyOccupancy': {
    'weekStart': '2026-11-23',
    'percent': 74,
    'previousWeekPercent': 68,
    'staff': <Object?>[],
  },
  'noShowAfterMinutes': 15,
  'noShows': [
    {
      'appointmentId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6d01',
      'startUtc': '2026-11-25T09:30:00Z',
      'customerName': 'Ece Koç',
      'version': 'W/"4"',
    },
  ],
};

Map<String, Object?> _queueItem(
  String id,
  String name,
  String start,
  String hold, {
  String? deposit,
}) => {
  'appointmentId': id,
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'branchName': 'Kadıköy',
  'timeZone': 'Europe/Istanbul',
  'customerName': name,
  'isNewCustomer': false,
  'serviceSummary': 'Saç kesimi',
  'startUtc': start,
  'endUtc': start,
  'holdExpiresUtc': hold,
  'createdUtc': '2026-11-25T08:00:00Z',
  'channel': 'Online',
  'depositStatus': deposit,
};

/// Onay kuyruğu: iki onay, bir kapora bekleyen.
Map<String, Object?> approvalQueueJson() => {
  'generatedUtc': '2026-11-25T09:10:00Z',
  'totalCount': 3,
  'earliestHoldExpiresUtc': '2026-11-25T10:45:00Z',
  'items': [
    _queueItem(
      '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6e01',
      'Selin Öztürk',
      '2026-11-25T13:00:00Z',
      '2026-11-25T10:45:00Z',
    ),
    _queueItem(
      '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6e02',
      'Burak Şen',
      '2026-11-25T14:00:00Z',
      '2026-11-25T11:30:00Z',
    ),
    _queueItem(
      '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6e03',
      'Gizem Arslan',
      '2026-11-25T11:30:00Z',
      '2026-11-25T10:30:00Z',
      deposit: 'Awaiting',
    ),
  ],
};

/// Tekrar zamanı (manageListRebookDueCustomers): 6 kişi, ilk ikisi.
Map<String, Object?> rebookDueJson() => {
  'items': [
    for (final (id, name) in [
      ('0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6f01', 'Burcu Aydın'),
      ('0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6f02', 'Seda Yıldız'),
    ])
      {
        'id': id,
        'fullName': name,
        'phone': '+905321234567',
        'visitCount': 6,
        'lastVisitOn': '2026-10-01',
        'usualIntervalDays': 35,
        'overdueDays': 20,
        'lastServiceNames': ['Saç kesimi'],
        'lastStaffNames': ['Mert Demir'],
      },
  ],
  'nextCursor': null,
  'total': 6,
};

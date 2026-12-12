// Kasa (Kasa, KasaBos, GunKapat) test verisi; sözleşme örneğiyle aynı
// biçimde (gerçek kişi yok).

Map<String, Object?> _money(int minor) => {
  'amountMinor': minor,
  'currency': 'TRY',
};

Map<String, Object?> _total(int minor, int count) => {
  'amount': _money(minor),
  'count': count,
};

Map<String, Object?> _payment(
  String id,
  String method,
  int minor,
  String paidUtc,
  String customer, {
  List<String> services = const [],
  bool isDeposit = false,
  bool balance = false,
  String? appointmentStartUtc,
  String purpose = 'Appointment',
}) => {
  'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6a$id',
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'method': method,
  'amount': _money(minor),
  'isDeposit': isDeposit,
  'status': 'Recorded',
  'paidUtc': paidUtc,
  'collectedByName': 'Defne Kaya',
  'purpose': purpose,
  'customer': {
    'brandCustomerId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b$id',
    'fullName': customer,
  },
  'serviceNames': services,
  'isBalanceAfterDeposit': balance,
  'appointmentStartUtc': ?appointmentStartUtc,
  'recordedAfterDayClose': false,
};

/// Açık gün, altı tahsilat (Kasa).
Map<String, Object?> cashDayJson() => {
  'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
  'date': '2026-11-25',
  'timeZone': 'Europe/Istanbul',
  'status': 'Open',
  'total': _total(1044000, 14),
  'cash': _total(345000, 6),
  'card': _total(589000, 5),
  'transfer': {
    ..._total(110000, 2),
    'depositAmount': _money(60000),
    'otherAmount': _money(50000),
  },
  'cashRefunded': _money(0),
  'expectedCash': _money(345000),
  'payments': [
    _payment(
      '01',
      'Card',
      124000,
      '2026-11-25T09:05:00Z',
      'Selin Öztürk',
      services: ['Boya', 'Fön'],
      balance: true,
    ),
    _payment(
      '02',
      'Cash',
      45000,
      '2026-11-25T08:40:00Z',
      'Okan Er',
      services: ['Saç kesimi'],
    ),
    _payment(
      '03',
      'PackageRedemption',
      0,
      '2026-11-25T08:35:00Z',
      'Melis Tunç',
      services: ['Manikür ve pedikür'],
    ),
    _payment(
      '04',
      'Transfer',
      15000,
      '2026-11-25T08:10:00Z',
      'Gizem Arslan',
      isDeposit: true,
      appointmentStartUtc: '2026-11-25T11:30:00Z',
    ),
    _payment(
      '05',
      'Cash',
      45000,
      '2026-11-25T07:20:00Z',
      'Ayşe Yılmaz',
      services: ['Saç kesimi'],
    ),
    _payment(
      '06',
      'Card',
      55000,
      '2026-11-25T07:05:00Z',
      'Can Demir',
      services: ['Sakal ve kesim'],
    ),
  ],
  'closing': null,
};

/// Tahsilatsız açık gün (KasaBos).
Map<String, Object?> emptyCashDayJson() => {
  ...cashDayJson(),
  'total': _total(0, 0),
  'cash': _total(0, 0),
  'card': _total(0, 0),
  'transfer': {
    ..._total(0, 0),
    'depositAmount': _money(0),
    'otherAmount': _money(0),
  },
  'expectedCash': _money(0),
  'payments': <Object?>[],
};

/// Kapatılmış gün (−50 ₺ fark).
Map<String, Object?> closedCashDayJson() => {
  ...cashDayJson(),
  'status': 'Closed',
  'closing': {
    'expectedCash': _money(345000),
    'countedCash': _money(340000),
    'differenceMinor': -5000,
    'difference': 'Shortage',
    'differenceNote': 'Bozuk para verildi',
    'closedByName': 'Defne Kaya',
    'closedUtc': '2026-11-25T17:10:00Z',
  },
};

/// Müşteri kartı Ödemeler sekmesi (MusteriKartiOdemeler): kalan, kapora,
/// paket satışı.
Map<String, Object?> customerPaymentsJson() => {
  'items': [
    _payment(
      '01',
      'Card',
      114000,
      '2026-11-25T08:40:00Z',
      'Selin Öztürk',
      services: ['Boya', 'Fön'],
      balance: true,
    ),
    _payment(
      '02',
      'Transfer',
      30000,
      '2026-11-23T10:00:00Z',
      'Selin Öztürk',
      isDeposit: true,
      appointmentStartUtc: '2026-11-25T07:30:00Z',
    ),
    {
      ..._payment(
        '03',
        'Cash',
        170000,
        '2026-10-01T08:00:00Z',
        'Selin Öztürk',
        purpose: 'CustomerPackage',
      ),
      'packageName': 'Fön paketi',
      'packageSessionCount': 5,
    },
  ],
  'nextCursor': null,
};

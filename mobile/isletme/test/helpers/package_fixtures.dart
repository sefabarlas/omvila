// Paketler (Paketler, PaketOlustur, PaketSat) test verisi; sözleşme
// örneğiyle aynı biçimde.
import 'appointment_fixtures.dart';

const fonPackageId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fc001';

Map<String, Object?> packageJson({
  String id = fonPackageId,
  String name = 'Fön paketi',
  int priceMinor = 100000,
  int sessions = 5,
  int validityDays = 90,
  int active = 18,
  bool isActive = true,
}) => {
  'id': id,
  'name': name,
  'price': {'amountMinor': priceMinor, 'currency': 'TRY'},
  'items': [
    {'serviceId': fonId, 'serviceName': 'Fön', 'sessionCount': sessions},
  ],
  'totalSessions': sessions,
  'validityDays': validityDays,
  'saleCommissionPercent': null,
  'isAvailableAllBranches': true,
  'isActive': isActive,
  'isTransferable': false,
  'soldCount': active + 10,
  'activeCount': active,
  'version': 'p1',
};

Map<String, Object?> packageListJson({List<Map<String, Object?>>? items}) => {
  'items':
      items ??
      [
        packageJson(),
        packageJson(
          id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fc002',
          name: 'Fön paketi · 10',
          priceMinor: 180000,
          sessions: 10,
          validityDays: 180,
          active: 9,
        ),
        packageJson(
          id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fc003',
          name: 'Keratin bakım',
          priceMinor: 480000,
          sessions: 3,
          validityDays: 180,
          active: 0,
          isActive: false,
        ),
      ],
  'overview': {
    'activeCustomerPackages': 46,
    'remainingSessions': 182,
    'soldThisMonth': 12,
    'soldThisMonthAmount': {'amountMinor': 1840000, 'currency': 'TRY'},
    'expiringSoon': 5,
    'usageRatePercent': 81,
  },
};

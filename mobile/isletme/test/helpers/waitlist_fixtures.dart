// Bekleme listesi (Bekleme, BeklemeBos, BeklemeSaatOner) test verisi;
// sözleşme örneğiyle aynı biçimde (gerçek kişi yok).
import 'appointment_fixtures.dart';

const keratinId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5d34';
const nurEntryId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa001';
const tugbaEntryId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa002';

Map<String, Object?> _entry(
  String id,
  String name,
  List<String> services,
  List<String> serviceIds, {
  required String joinedUtc,
  String? staffName,
  List<String> dates = const [],
  List<String> windows = const [],
  Map<String, Object?>? offer,
}) => {
  'id': id,
  'branchId': branchId,
  'status': 'Waiting',
  'customer': {
    'brandCustomerId': '${id.substring(0, 32)}9999',
    'fullName': name,
  },
  'serviceIds': serviceIds,
  'serviceNames': services,
  'preferredStaffId': staffName == null ? null : defneId,
  'preferredStaffName': staffName,
  'acceptOtherStaff': false,
  'dates': dates,
  'timeWindows': windows,
  'note': null,
  'joinedUtc': joinedUtc,
  'source': 'Online',
  'pendingOffer': offer,
  'version': 'W/"5"',
};

/// Bekleyen iki kişi: Nur Ateş'e teklif gitmiş, Tuğba Er bekliyor.
Map<String, Object?> waitlistJson({bool empty = false}) => {
  'branchId': branchId,
  'timeZone': 'Europe/Istanbul',
  'generatedUtc': '2026-11-25T09:04:00Z',
  'items': empty
      ? <Object?>[]
      : [
          _entry(
            nurEntryId,
            'Nur Ateş',
            ['Fön'],
            [fonId],
            staffName: 'Defne Kaya',
            dates: ['2026-11-27', '2026-11-28'],
            windows: ['Morning'],
            joinedUtc: '2026-11-22T10:00:00Z',
            offer: {
              'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa101',
              'status': 'Pending',
              'startUtc': '2026-11-27T08:00:00Z',
              'endUtc': '2026-11-27T08:30:00Z',
              'staffId': defneId,
              'staffName': 'Defne Kaya',
              'offeredUtc': '2026-11-25T09:00:00Z',
              'holdExpiresUtc': '2026-11-25T09:15:00Z',
            },
          ),
          _entry(
            tugbaEntryId,
            'Tuğba Er',
            ['Keratin'],
            [keratinId],
            staffName: 'Defne Kaya',
            windows: ['Afternoon'],
            joinedUtc: '2026-11-19T12:00:00Z',
          ),
        ],
  'overview': {
    'waitingCount': empty ? 0 : 2,
    'oldestJoinedUtc': empty ? null : '2026-11-19T12:00:00Z',
    'convertedThisMonth': 11,
    'offerHoldMinutes': 15,
  },
};

/// Günün boş saati: 15:30 (öğleden sonra), Defne, 1 sa 30 dk.
Map<String, Object?> waitlistSlotsJson(String date, {bool morning = false}) {
  final start = DateTime.parse('${date}T12:30:00Z');
  return {
    'timeZone': 'Europe/Istanbul',
    'date': date,
    'slots': [
      {
        'startUtc': start.toIso8601String(),
        'localTime': '15:30',
        'period': morning ? 'Morning' : 'Afternoon',
        'items': [
          {
            'serviceId': keratinId,
            'staffId': defneId,
            'staffName': 'Defne Kaya',
            'startUtc': start.toIso8601String(),
            'endUtc': start.add(const Duration(minutes: 90)).toIso8601String(),
          },
        ],
        'total': {'amountMinor': 250000, 'currency': 'TRY'},
      },
    ],
    'unavailableTimes': <String>[],
  };
}

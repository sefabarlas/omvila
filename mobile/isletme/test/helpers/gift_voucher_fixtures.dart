// Hediye çekleri (HediyeCekleri, HediyeCekiSat) test verisi; sözleşme
// örneğiyle aynı biçimde (gerçek kişi yok).
import 'appointment_fixtures.dart';

Map<String, Object?> voucherJson({
  required String id,
  required String code,
  int amountMinor = 100000,
  int? balanceMinor,
  String expiresOn = '2027-11-25',
  String? purchaser = 'Nur Ateş',
  String status = 'Active',
}) => {
  'id': id,
  'code': code.replaceAll('-', ''),
  'displayCode': code,
  'branchId': branchId,
  'branchName': 'Kadıköy',
  'amount': {'amountMinor': amountMinor, 'currency': 'TRY'},
  'balance': {'amountMinor': balanceMinor ?? amountMinor, 'currency': 'TRY'},
  'soldUtc': '2026-11-25T09:00:00Z',
  'expiresOn': expiresOn,
  'purchaser': purchaser == null
      ? null
      : {
          'brandCustomerId': '${id.substring(0, 32)}0b01',
          'fullName': purchaser,
          'phoneMasked': '0532 *** ** 21',
        },
  'status': status,
  'version': 'W/"1"',
};

Map<String, Object?> voucherPageJson({List<Map<String, Object?>>? items}) => {
  'items':
      items ??
      [
        voucherJson(
          id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd001',
          code: '7K4M-Q2PX',
        ),
        voucherJson(
          id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd002',
          code: 'H4QA-9VJX',
          amountMinor: 200000,
          balanceMinor: 125000,
          expiresOn: '2027-10-14',
          purchaser: 'Ayşe Yılmaz',
        ),
        voucherJson(
          id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd003',
          code: 'PN3F-8LKD',
          balanceMinor: 30000,
          expiresOn: '2026-12-01',
          purchaser: null,
        ),
      ],
  'nextCursor': null,
  'summary': {
    'activeCount': items == null ? 18 : 0,
    'activeBalance': {'amountMinor': 2135000, 'currency': 'TRY'},
    'soldThisMonthCount': items == null ? 6 : 0,
    'soldThisMonthAmount': {'amountMinor': 600000, 'currency': 'TRY'},
    'expiringSoonCount': items == null ? 3 : 0,
    'redeemedThisMonth': {'amountMinor': 104000, 'currency': 'TRY'},
  },
};

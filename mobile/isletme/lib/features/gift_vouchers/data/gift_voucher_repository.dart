import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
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

// Hediye çeki değerleri uygulamaya gelmediği için tek yerde
// (sureler-ve-ayarlar.md § Hediye çeki; panelle aynı).

/// `GiftVoucherExpiringSoonDays`: "Süresi yaklaşan" ve son günün uyarı rengi.
const giftVoucherExpiringSoonDays = 30;

/// Durum süzgeci (varsayılan Aktif).
enum GiftVoucherFilter {
  /// "Aktif".
  active('Active', 'Aktif'),

  /// "Kullanıldı".
  redeemed('Redeemed', 'Kullanıldı'),

  /// "Süresi doldu".
  expired('Expired', 'Süresi doldu'),

  /// "İptal".
  cancelled('Cancelled', 'İptal'),

  /// "Tümü".
  all('All', 'Tümü');

  new(this.value, this.label);

  /// Sorgu değeri.
  final String value;

  /// Çip metni.
  final String label;
}

/// Süzgeç ve kod parçası.
typedef GiftVoucherQuery = ({GiftVoucherFilter filter, String q});

/// Hediye çekleri (`payment.collect`): ilk sayfa ve üst bloklar.
final FutureProviderFamily<GiftVoucherPage, GiftVoucherQuery>
giftVouchersProvider = FutureProvider.autoDispose
    .family<GiftVoucherPage, GiftVoucherQuery>(
      (ref, query) => _call(
        () => ref
            .watch(apiProvider)
            .getManageSalesApi()
            .manageListGiftVouchers(
              status: query.filter.value,
              q: query.q.isEmpty ? null : query.q,
            ),
      ),
    );

/// Arama: tire ve boşluk dışındaki harf ve rakamlar, büyük harf (sunucu da
/// aynı biçimde arar).
String codeQuery(String text) =>
    text.replaceAll(RegExp('[^0-9a-zA-Z]'), '').toUpperCase();

/// Aktif ve son günü bugünden itibaren 30 gün içinde mi.
bool isExpiringSoon(GiftVoucherSummary v, String today) {
  if (v.status != GiftVoucherStatus.active) {
    return false;
  }

  final days = daysBetween(today, localDateOf(v.expiresOn));
  return days >= 0 && days <= giftVoucherExpiringSoonDays;
}

/// "25 Kas 2027".
String shortDateWithYear(String localDate) =>
    '${formatDate(localDate, DateStyle.dayMonthShort)} '
    '${localDate.substring(0, 4)}';

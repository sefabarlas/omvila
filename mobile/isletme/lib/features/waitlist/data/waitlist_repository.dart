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

/// Şubenin bekleme listesi (Bekleme, BeklemeBos; `waitlist.manage`).
final FutureProviderFamily<WaitlistList, String> waitlistProvider =
    FutureProvider.autoDispose.family<WaitlistList, String>(
      (ref, branchId) => _call(
        () => ref
            .watch(apiProvider)
            .getManageWaitlistApi()
            .manageListWaitlist(branchId: branchId),
      ),
    );

/// Bekleme eylemleri (If-Match).
class WaitlistActions {
  /// Eylemler.
  const new(this._api);

  final OmvilaApi _api;

  ManageWaitlistApi get _waitlist => _api.getManageWaitlistApi();

  /// "Saat öner" (BeklemeSaatOner): teklif müşteriye gider.
  Future<WaitlistEntryView> offer(
    WaitlistEntryView e, {
    required DateTime startUtc,
    required String staffId,
  }) => _call(
    () => _waitlist.manageOfferSlot(
      entryId: e.id,
      ifMatch: ifMatch(e.version),
      waitlistOfferRequest: WaitlistOfferRequest(
        startUtc: startUtc,
        staffId: staffId,
      ),
    ),
  );

  /// "Teklifi geri al": kişi listede kalır, bildirim gitmez.
  Future<WaitlistEntryView> withdraw(WaitlistEntryView e) => _call(
    () => _waitlist.manageWithdrawWaitlistOffer(
      entryId: e.id,
      ifMatch: ifMatch(e.version),
    ),
  );
}

/// Bekleme eylemleri.
final waitlistActionsProvider = Provider<WaitlistActions>(
  (ref) => WaitlistActions(ref.watch(apiProvider)),
);

const Map<WaitlistTimeWindow, String> _windowText = {
  WaitlistTimeWindow.morning: 'sabah',
  WaitlistTimeWindow.afternoon: 'öğleden sonra',
  WaitlistTimeWindow.evening: 'akşam',
};

/// Tercih: ardışık günler tek aralık ("Per–Cum"), ayrık günler virgülle;
/// saat dilimleri ardından ("Per–Cum · sabah"). Gün yoksa "Herhangi bir
/// gün"; saat dilimi yoksa veya hepsiyse yazılmaz. Panelle aynı kural.
String preferenceLabel(List<String> dates, List<WaitlistTimeWindow> windows) {
  final sorted = [...dates]..sort();
  final runs = <List<String>>[];
  for (final d in sorted) {
    if (runs.isNotEmpty && addDays(runs.last.last, 1) == d) {
      runs.last.add(d);
    } else {
      runs.add([d]);
    }
  }

  String day(String d) => formatDate(d, DateStyle.weekdayShort);
  final days = runs.isEmpty
      ? 'Herhangi bir gün'
      : runs
            .map(
              (r) => r.length == 1
                  ? day(r.first)
                  : '${day(r.first)}–${day(r.last)}',
            )
            .join(', ');
  final ordered = [
    for (final w in _windowText.keys)
      if (windows.contains(w)) w,
  ];
  return ordered.isEmpty || ordered.length == _windowText.length
      ? days
      : '$days · ${ordered.map((w) => _windowText[w]).join(' veya ')}';
}

/// "3 gündür bekliyor"; aynı gün "bugün eklendi".
String waitingSinceLabel(String joinedDate, String today) {
  final days = daysBetween(joinedDate, today);
  return days <= 0 ? 'bugün eklendi' : '$days gündür bekliyor';
}

/// "en eskisi 6 gündür"; aynı gün "en eskisi bugün eklendi".
String oldestLabel(String joinedDate, String today) {
  final days = daysBetween(joinedDate, today);
  return days <= 0 ? 'en eskisi bugün eklendi' : 'en eskisi $days gündür';
}

/// Personelin ilk adı ("Alya"); tercih yoksa "Fark etmez".
String staffFirstName(String? fullName) =>
    fullName == null ? 'Fark etmez' : fullName.split(' ').first;

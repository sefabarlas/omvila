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

/// Bir yüklemede gelen satır (sözleşmedeki varsayılan sayfa boyu).
const rebookPageSize = 50;

/// Tekrar zamanı gelen müşteriler (MusterilerTekrar; customer.phone.view).
/// Gecikmeye göre sıralı ilk sayfa.
final FutureProvider<List<RebookDueCustomer>> rebookDueProvider =
    FutureProvider.autoDispose<List<RebookDueCustomer>>(
      (ref) async => (await _call(
        () => ref
            .watch(apiProvider)
            .getManageCustomersApi()
            .manageListRebookDueCustomers(),
      )).items,
    );

/// "Arandı": müşteri bir süre listeden düşer; bildirim üretmez.
Future<void> markCustomerCalled(OmvilaApi api, String customerId) => _call(
  () => api.getManageCustomersApi().manageMarkCustomerCalled(
    brandCustomerId: customerId,
  ),
);

/// Olağan aralık: "6 haftada bir", iki haftadan kısaysa "10 günde bir".
String usualIntervalLabel(int days) =>
    days < 14 ? '$days günde bir' : '${(days / 7).round()} haftada bir';

/// Gecikme: "6 hafta gecikti", bir haftadan azsa "4 gün gecikti".
String overdueLabel(int days) =>
    days < 7 ? '$days gün gecikti' : '${(days / 7).round()} hafta gecikti';

/// Son ziyaret: "2 Eylül · Dip boya · Can" (personel ilk adıyla).
String lastVisitLine(RebookDueCustomer c) => [
  formatDate(localDateOf(c.lastVisitOn), DateStyle.dayMonth),
  if (c.lastServiceNames.isNotEmpty) c.lastServiceNames.join(', '),
  if (c.lastStaffNames.isNotEmpty)
    c.lastStaffNames.map((n) => n.split(' ').first).join(', '),
].join(' · ');

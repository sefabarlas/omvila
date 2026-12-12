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

/// Kasası açılan gün: şube ve yerel gün ("2026-11-25").
typedef CashDayKey = ({String branchId, String date});

/// Günün kasası (Kasa, KasaBos; `payment.collect`).
final FutureProviderFamily<CashDay, CashDayKey> cashDayProvider = FutureProvider
    .autoDispose
    .family<CashDay, CashDayKey>(
      (ref, key) => _call(
        () => ref
            .watch(apiProvider)
            .getManageSalesApi()
            .manageGetCashDay(
              branchId: key.branchId,
              date: parseLocalDate(key.date),
            ),
      ),
    );

/// "Günü kapat" (GunKapat; `cash.close`). Aynı sayım tekrar denenirken
/// aynı [key] gider.
Future<CashDay> closeCashDay(
  OmvilaApi api, {
  required CashDayKey day,
  required String key,
  required Money countedCash,
  String? differenceNote,
}) => _call(
  () => api.getManageSalesApi().manageCloseCashDay(
    idempotencyKey: key,
    cashDayCloseRequest: CashDayCloseRequest(
      branchId: day.branchId,
      date: parseLocalDate(day.date),
      countedCash: countedCash,
      differenceNote: differenceNote,
    ),
  ),
);

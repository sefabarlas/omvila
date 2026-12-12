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

/// Paket tanımları ve üst kartlar (Paketler), şubeye göre.
final FutureProviderFamily<PackageList, String> packagesProvider =
    FutureProvider.autoDispose.family<PackageList, String>(
      (ref, branchId) => _call(
        () => ref
            .watch(apiProvider)
            .getManagePackagesApi()
            .manageListPackages(branchId: branchId),
      ),
    );

/// Paket oluşturur ([existing] null) veya düzenler (If-Match).
Future<PackageDefinition> savePackage(
  OmvilaApi api,
  PackageWrite body, {
  required String idempotencyKey,
  PackageDefinition? existing,
}) {
  final packages = api.getManagePackagesApi();
  return _call(
    () => existing == null
        ? packages.manageCreatePackage(
            idempotencyKey: idempotencyKey,
            packageWrite: body,
          )
        : packages.manageUpdatePackage(
            ifMatch: ifMatch(existing.version),
            packageId: existing.id,
            packageWrite: body,
          ),
  );
}

/// "Geçerlilik" seçenekleri (gün; panelle aynı).
const validityOptions = <(int, String)>[
  (30, '1 ay'),
  (60, '2 ay'),
  (90, '3 ay'),
  (120, '4 ay'),
  (180, '6 ay'),
  (270, '9 ay'),
  (365, '12 ay'),
];

/// 90 → "3 ay"; seçeneklerde olmayan süre gün olarak ("45 gün").
String validityLabel(int days) {
  for (final (d, label) in validityOptions) {
    if (d == days) {
      return label;
    }
  }

  return '$days gün';
}

/// "5 seans · 3 ay · 18 aktif" (Paket tanımları satırı).
String packageDetail(PackageDefinition p) =>
    '${p.totalSessions} seans · ${validityLabel(p.validityDays)} · '
    '${p.activeCount} aktif';

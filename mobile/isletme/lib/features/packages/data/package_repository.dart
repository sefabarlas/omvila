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

/// "Müşteriye paket sat" (`package.sell`); tahsilat kaydı ve satış primi
/// sunucuda. Idempotency-Key tekrar denemede aynı.
Future<CustomerPackage> sellPackage(
  OmvilaApi api, {
  required String customerId,
  required PackageSaleRequest body,
  required String idempotencyKey,
}) => _call(
  () => api.getManageCustomersApi().manageSellPackage(
    idempotencyKey: idempotencyKey,
    brandCustomerId: customerId,
    packageSaleRequest: body,
  ),
);

/// "6 × Manikür, 2 × Kalıcı oje" (PaketSat "İçerik").
String contentsLabel(PackageDefinition p) =>
    [for (final i in p.items) '${i.sessionCount} × ${i.serviceName}']
        .join(', ');

const _ones = [
  '',
  'bir',
  'iki',
  'üç',
  'dört',
  'beş',
  'altı',
  'yedi',
  'sekiz',
  'dokuz',
];
const _tens = [
  '',
  'on',
  'yirmi',
  'otuz',
  'kırk',
  'elli',
  'altmış',
  'yetmiş',
  'seksen',
  'doksan',
];

/// Yılın okunuşunun son sözcüğü: 2027 → "yedi", 2030 → "otuz".
String _yearLastWord(int year) {
  if (year % 10 != 0) {
    return _ones[year % 10];
  }

  if (year % 100 != 0) {
    return _tens[(year % 100) ~/ 10];
  }

  return year % 1000 != 0 ? 'yüz' : 'bin';
}

/// Yönelme eki: "yedi" → "ye", "otuz" → "a".
String _dativeSuffix(String word) {
  const vowels = 'aıoueiöü';
  final last = word.split('').lastWhere(vowels.contains);
  final e = 'eiöü'.contains(last) ? 'e' : 'a';
  return vowels.contains(word[word.length - 1]) ? 'y$e' : e;
}

/// "2027-02-20" → "20 Şubat 2027'ye kadar" (PaketSat "Geçerlilik").
String untilLabel(String localDate) {
  final year = int.parse(localDate.substring(0, 4));
  return "${formatDate(localDate, DateStyle.dayMonth)} $year'"
      '${_dativeSuffix(_yearLastWord(year))} kadar';
}

/// "Seans geri ver" (PaketSeansGeriVer): Gelmedi randevuda yanan seans
/// pakete döner; kullanım silinmez (`package.sell`).
Future<CustomerPackage> restorePackageSession(
  OmvilaApi api,
  CustomerPackage package,
  String usageId,
) => _call(
  () => api.getManagePackagesApi().manageRestorePackageSession(
    ifMatch: ifMatch(package.version),
    customerPackageId: package.id,
    usageId: usageId,
  ),
);

/// "Paketi devret" (PaketDevret): kalan seanslar başka müşteriye geçer;
/// geri alınmaz (`package.sell`).
Future<CustomerPackage> transferCustomerPackage(
  OmvilaApi api,
  CustomerPackage package,
  String toCustomerId, {
  required String idempotencyKey,
}) => _call(
  () => api.getManagePackagesApi().manageTransferCustomerPackage(
    ifMatch: ifMatch(package.version),
    idempotencyKey: idempotencyKey,
    customerPackageId: package.id,
    packageTransferRequest: PackageTransferRequest(
      toBrandCustomerId: toCustomerId,
    ),
  ),
);

/// Gelmedi randevuda yanmış, geri dönmemiş seanslar ("Seans geri ver"
/// adayları).
List<PackageSessionUsageView> burnedSessions(CustomerPackage p) => [
  for (final u in p.usages ?? const <PackageSessionUsageView>[])
    if (u.isNoShow && u.revertedUtc == null) u,
];

/// "Fön · 2 seans": kalan seansı olan kalemler.
String remainingContents(CustomerPackage p) => [
  for (final i in p.items)
    if (i.remainingSessions > 0)
      '${i.serviceName} · ${i.remainingSessions} seans',
].join(', ');

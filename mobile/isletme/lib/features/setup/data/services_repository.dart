import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/setup/data/service_form.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Hizmetler ekranının verisi: seçili şubenin fiyatlarıyla hizmetler ve
/// kategoriler. Pasif hizmetler (B8) ayrı listededir; seçimlerde ve sayılarda
/// yer almaz.
typedef ServicesData = ({
  String branchName,
  List<Service> services,
  List<Service> inactive,
  List<ServiceCategory> categories,
});

/// Hizmetler (Hizmetler, HizmetlerBos).
final FutureProvider<ServicesData> catalogServicesProvider =
    FutureProvider.autoDispose<ServicesData>((ref) async {
      final api = ref.watch(apiProvider).getManageCatalogApi();
      final branch = await watchCurrentBranch(ref);
      final (services, categories) = await (
        _call(
          () => api.manageListServices(
            branchId: branch.id,
            includeInactive: true,
          ),
        ),
        _call(api.manageListServiceCategories),
      ).wait;
      return (
        branchName: branch.name,
        services: [
          for (final s in services.items)
            if (s.isActive) s,
        ],
        inactive: [
          for (final s in services.items)
            if (!s.isActive) s,
        ],
        categories: [
          for (final c in [
            ...categories.items,
          ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
            if (c.isActive) c,
        ],
      );
    });

/// İşletme türünün hazır hizmet listesi (HizmetSablon).
final FutureProvider<({IndustryCode industry, List<ServiceTemplate> items})>
templatesProvider = FutureProvider.autoDispose((ref) async {
  final industry = await ref.watch(brandIndustryProvider.future);
  final response = await _call(
    () => ref
        .watch(apiProvider)
        .getManageCatalogApi()
        .manageListServiceTemplates(industryCode: industry),
  );
  return (industry: industry, items: response.items);
});

/// Hizmet ekle/düzenle verisi (HizmetEkle).
typedef ServiceFormData = ({
  String branchId,
  String branchName,
  List<ServiceCategory> categories,
  List<StaffSummary> staff,

  /// Aktif IBAN var mı; yoksa kapora değiştirilemez.
  bool depositAvailable,

  /// Havale süresi; hesap okunamazsa (yalnız sahip, settings.payment) null.
  int? transferWindowMinutes,

  /// Düzenlenen hizmet, şube fiyatıyla (liste kaydı).
  Service? resolved,

  /// Düzenlenen hizmetin genel kaydı (sürüm ve formda olmayan alanlar).
  Service? base,
});

/// Hizmet ekle (null) veya düzenle (hizmet kimliği).
final FutureProviderFamily<ServiceFormData, String?> serviceFormProvider =
    FutureProvider.autoDispose.family<ServiceFormData, String?>((
      ref,
      serviceId,
    ) async {
      final api = ref.watch(apiProvider);
      final branch = await watchCurrentBranch(ref);
      final (catalog, staff, depositAvailable) = await (
        ref.watch(catalogServicesProvider.future),
        ref.watch(staffProvider(branch.id).future),
        ref.watch(depositAvailableProvider.future),
      ).wait;
      int? window;
      if (depositAvailable) {
        try {
          final account = await _call(
            api.getManageBrandApi().manageGetBankAccount,
          );
          window = int.tryParse(account.transferWindowMinutes.value);
        } on ApiProblem {
          window = null;
        }
      }

      final resolved = serviceId == null
          ? null
          : [
              ...catalog.services,
              ...catalog.inactive,
            ].firstWhere((s) => s.id == serviceId);
      final base = serviceId == null
          ? null
          : await _call(
              () => api.getManageCatalogApi().manageGetService(
                serviceId: serviceId,
              ),
            );
      return (
        branchId: branch.id,
        branchName: branch.name,
        categories: catalog.categories,
        staff: staff,
        depositAvailable: depositAvailable,
        transferWindowMinutes: window,
        resolved: resolved,
        base: base,
      );
    });

/// Hazır listeden eklenecek kalem.
typedef TemplatePick = ({String templateId, int priceMinor});

/// Katalog işlemleri.
final catalogActionsProvider = Provider<CatalogActions>(CatalogActions.new);

/// Kategori ve hazır listeden hizmet ekleme.
class CatalogActions {
  /// İşlemler.
  const new(this._ref);

  final Ref _ref;

  ManageCatalogApi get _api => _ref.read(apiProvider).getManageCatalogApi();

  /// Kategori ekler.
  Future<void> addCategory(String name) async {
    await _call(
      () => _api.manageCreateServiceCategory(
        serviceCategoryWrite: ServiceCategoryWrite(name: name),
      ),
    );
    _ref.invalidate(catalogServicesProvider);
  }

  /// Hizmeti ekler veya günceller (If-Match). Şubeye özel fiyatı olan
  /// hizmette genel fiyat değişmez, fiyat şubeye yazılır.
  Future<void> saveService(
    ServiceFormData data,
    ServiceDraft draft,
    String idempotencyKey,
  ) async {
    final resolved = data.resolved;
    final base = data.base;
    if (resolved == null || base == null) {
      await _call(
        () => _api.manageCreateService(
          idempotencyKey: idempotencyKey,
          serviceWrite: draft.toWrite(depositOn: data.depositAvailable),
        ),
      );
    } else {
      final branchPrice = resolved.isBranchPrice ?? false;
      await _call(
        () => _api.manageUpdateService(
          ifMatch: ifMatch(base.version),
          serviceId: base.id,
          serviceWrite: draft.toWrite(
            depositOn: data.depositAvailable,
            base: base,
            keepBasePrice: branchPrice,
          ),
        ),
      );
      final price = parseMoneyInput(draft.price.trim())!;
      if (branchPrice && price != resolved.price.amountMinor) {
        await _call(
          () => _api.manageSetBranchServicePrice(
            serviceId: base.id,
            branchId: data.branchId,
            branchServicePrice: BranchServicePrice(
              price: Money(amountMinor: price, currency: MoneyCurrencyEnum.TRY),
              isAvailable: true,
              durationOverrideMinutes:
                  resolved.durationMinutes == base.durationMinutes
                  ? null
                  : resolved.durationMinutes,
            ),
          ),
        );
      }
    }

    _ref
      ..invalidate(catalogServicesProvider)
      ..invalidate(onboardingProvider);
  }

  /// Pasifleştirir veya etkinleştirir (B8): güncel genel kayıt okunur, yalnız
  /// durum değişir; fiyat, personel ve aşamalar korunur.
  Future<void> setServiceActive(
    String serviceId, {
    required bool active,
  }) async {
    final current = await _call(
      () => _api.manageGetService(serviceId: serviceId),
    );
    await _call(
      () => _api.manageUpdateService(
        ifMatch: ifMatch(current.version),
        serviceId: serviceId,
        serviceWrite: withActive(current, active: active),
      ),
    );
    _ref
      ..invalidate(catalogServicesProvider)
      ..invalidate(onboardingProvider);
  }

  /// Hazır listeden ekler (kategoriler yoksa sunucu oluşturur); eklenen
  /// hizmet sayısı döner.
  Future<int> addFromTemplates(
    List<TemplatePick> picks,
    String idempotencyKey,
  ) async {
    final result = await _call(
      () => _api.manageCreateServicesFromTemplates(
        idempotencyKey: idempotencyKey,
        manageCreateServicesFromTemplatesRequest:
            ManageCreateServicesFromTemplatesRequest(
              items: [
                for (final p in picks)
                  ManageCreateServicesFromTemplatesRequestItemsInner(
                    templateId: p.templateId,
                    price: Money(
                      amountMinor: p.priceMinor,
                      currency: MoneyCurrencyEnum.TRY,
                    ),
                  ),
              ],
            ),
      ),
    );
    _ref
      ..invalidate(catalogServicesProvider)
      ..invalidate(onboardingProvider);
    return result.items.length;
  }
}

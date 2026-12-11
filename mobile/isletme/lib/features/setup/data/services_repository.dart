import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Hizmetler ekranının verisi: ilk şubenin fiyatlarıyla hizmetler ve
/// kategoriler.
typedef ServicesData = ({
  String branchName,
  List<Service> services,
  List<ServiceCategory> categories,
});

/// Hizmetler (Hizmetler, HizmetlerBos).
final FutureProvider<ServicesData> catalogServicesProvider =
    FutureProvider.autoDispose<ServicesData>((ref) async {
      final session = await ref.watch(authControllerProvider.future);
      final api = ref.watch(apiProvider).getManageCatalogApi();
      final branch = session!.branches.first;
      final (services, categories) = await (
        _call(() => api.manageListServices(branchId: branch.id)),
        _call(api.manageListServiceCategories),
      ).wait;
      return (
        branchName: branch.name,
        services: services.items,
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
